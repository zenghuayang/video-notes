#!/bin/bash
# video-utils.sh - 视频链接解析和缩略图URL生成工具
# 用法：
#   解析视频ID：  ./video-utils.sh parse "<url>"
#   获取缩略图：  ./video-utils.sh thumbnail "<url>" [default|mq|hq|sd|maxres]
#   识别平台：    ./video-utils.sh platform "<url>"

set -euo pipefail

# 解析视频平台和ID
parse_url() {
    local url="$1"

    # YouTube 各种格式
    if [[ "$url" =~ youtube\.com/watch\?v=([a-zA-Z0-9_-]{11}) ]]; then
        echo "platform=youtube"
        echo "video_id=${BASH_REMATCH[1]}"
        return 0
    elif [[ "$url" =~ youtu\.be/([a-zA-Z0-9_-]{11}) ]]; then
        echo "platform=youtube"
        echo "video_id=${BASH_REMATCH[1]}"
        return 0
    elif [[ "$url" =~ youtube\.com/embed/([a-zA-Z0-9_-]{11}) ]]; then
        echo "platform=youtube"
        echo "video_id=${BASH_REMATCH[1]}"
        return 0
    elif [[ "$url" =~ youtube\.com/shorts/([a-zA-Z0-9_-]{11}) ]]; then
        echo "platform=youtube"
        echo "video_id=${BASH_REMATCH[1]}"
        return 0
    fi

    # Bilibili 各种格式
    if [[ "$url" =~ bilibili\.com/video/(BV[a-zA-Z0-9]+) ]]; then
        echo "platform=bilibili"
        echo "video_id=${BASH_REMATCH[1]}"
        # 检查是否有分P
        local page_num="1"
        if [[ "$url" =~ p=([0-9]+) ]]; then
            page_num="${BASH_REMATCH[1]}"
        fi
        echo "page=${page_num}"
        return 0
    elif [[ "$url" =~ bilibili\.com/video/(av[0-9]+) ]]; then
        echo "platform=bilibili"
        echo "video_id=${BASH_REMATCH[1]}"
        local page_num="1"
        if [[ "$url" =~ p=([0-9]+) ]]; then
            page_num="${BASH_REMATCH[1]}"
        fi
        echo "page=${page_num}"
        return 0
    fi

    # 其他平台
    echo "platform=unknown"
    echo "video_id="
    echo "url=$url"
    return 0
}

# 生成缩略图URL
get_thumbnail() {
    local url="$1"
    local quality="${2:-hq}"

    local platform=""
    local video_id=""

    # 解析
    while IFS='=' read -r key value; do
        case "$key" in
            platform) platform="$value" ;;
            video_id) video_id="$value" ;;
        esac
    done < <(parse_url "$url")

    case "$platform" in
        youtube)
            case "$quality" in
                default) echo "https://img.youtube.com/vi/${video_id}/default.jpg" ;;
                mq)      echo "https://img.youtube.com/vi/${video_id}/mqdefault.jpg" ;;
                hq)      echo "https://img.youtube.com/vi/${video_id}/hqdefault.jpg" ;;
                sd)      echo "https://img.youtube.com/vi/${video_id}/sddefault.jpg" ;;
                maxres)  echo "https://img.youtube.com/vi/${video_id}/maxresdefault.jpg" ;;
                *)       echo "https://img.youtube.com/vi/${video_id}/hqdefault.jpg" ;;
            esac
            ;;
        bilibili)
            # Bilibili 缩略图需要从页面获取，这里返回页面URL供webReader使用
            echo "Bilibili缩略图需从页面提取，请使用webReader获取og:image"
            ;;
        *)
            echo "不支持的平台缩略图获取"
            ;;
    esac
}

# 获取平台名
get_platform() {
    local url="$1"
    while IFS='=' read -r key value; do
        if [[ "$key" == "platform" ]]; then
            echo "$value"
            return
        fi
    done < <(parse_url "$url")
    echo "unknown"
}

# 下载字幕
# 用法: download_subs "<url>" "<output_dir>" [subtitle_langs]
# 输出: subtitle_path=<文件路径> 或 subtitle_path= 表示失败
download_subs() {
    local url="$1"
    local output_dir="$2"
    local langs="${3:-zh-Hans,zh,en}"

    # 检查 yt-dlp 是否安装
    if ! command -v yt-dlp &>/dev/null; then
        echo "subtitle_path="
        echo "error=yt-dlp not installed"
        return 1
    fi

    mkdir -p "$output_dir"

    # 优先尝试自动生成字幕，没有时再尝试手动上传字幕
    # --write-auto-sub: 下载自动生成的字幕（优先）
    # --write-sub: 下载手动上传的字幕（回退）
    # --skip-download: 不下载视频本身
    # --convert-subs srt: 统一转为 srt 格式（比 vtt 更易解析）

    # 第一步：尝试自动生成字幕
    yt-dlp \
        --write-auto-sub \
        --sub-lang "$langs" \
        --skip-download \
        --convert-subs srt \
        -o "${output_dir}/subtitle" \
        "$url" 2>/dev/null

    # 查找自动字幕文件
    local sub_file=""
    sub_file=$(find "$output_dir" -name "*.srt" -type f 2>/dev/null | head -1)

    # 第二步：如果没有自动字幕，尝试手动上传字幕
    if [[ -z "$sub_file" || ! -f "$sub_file" ]]; then
        yt-dlp \
            --write-sub \
            --sub-lang "$langs" \
            --skip-download \
            --convert-subs srt \
            -o "${output_dir}/subtitle" \
            "$url" 2>/dev/null

        sub_file=$(find "$output_dir" -name "*.srt" -type f 2>/dev/null | head -1)
    fi

    if [[ -n "$sub_file" && -f "$sub_file" ]]; then
        echo "subtitle_path=${sub_file}"
    else
        echo "subtitle_path="
        echo "error=no subtitle found"
    fi
}

# 读取字幕文件内容（清理格式标签）
# 用法: read_subs "<srt_file_path>"
# 输出: 纯文本字幕内容（带时间戳）
read_subs() {
    local sub_file="$1"
    if [[ ! -f "$sub_file" ]]; then
        echo "error=file not found: $sub_file"
        return 1
    fi

    # 读取 srt 文件，去除序号行和空行，保留时间戳和文本
    # SRT 格式: 序号\n 时间轴\n 文本\n\n
    # 转换为: [MM:SS] 文本 格式
    awk '
    BEGIN { idx=0; time=""; text="" }
    /^[0-9]+$/ { idx=$1; next }
    /^[0-9]{2}:[0-9]{2}/ {
        # 提取开始时间（取前5位 MM:SS）
        split($1, t, ",")
        time = substr(t[1], 1, 5)
        next
    }
    /^[[:space:]]*$/ {
        if (text != "") {
            # 去除 HTML 标签
            gsub(/<[^>]*>/, "", text)
            if (time != "") print "[" time "] " text
            text = ""
        }
        next
    }
    {
        if (text == "") text = $0
        else text = text " " $0
    }
    END {
        if (text != "") {
            gsub(/<[^>]*>/, "", text)
            if (time != "") print "[" time "] " text
        }
    }
    ' "$sub_file"
}

# 清理字幕临时文件
# 用法: cleanup_subs "<output_dir>"
cleanup_subs() {
    local output_dir="$1"
    rm -f "${output_dir}/subtitle."*.srt "${output_dir}/subtitle."*.vtt
    # 如果目录为空则删除
    rmdir "$output_dir" 2>/dev/null || true
}

# 主入口
case "${1:-help}" in
    parse)
        parse_url "$2"
        ;;
    thumbnail)
        get_thumbnail "$2" "${3:-hq}"
        ;;
    platform)
        get_platform "$2"
        ;;
    download-subs)
        download_subs "$2" "$3" "$4"
        ;;
    read-subs)
        read_subs "$2"
        ;;
    cleanup-subs)
        cleanup_subs "$2"
        ;;
    help|*)
        echo "用法："
        echo "  $0 parse '<url>'                    - 解析视频URL，输出平台和ID"
        echo "  $0 thumbnail '<url>' [质量]           - 获取缩略图URL"
        echo "  $0 platform '<url>'                 - 识别视频平台"
        echo "  $0 download-subs '<url>' '<dir>' [语言] - 下载字幕到指定目录"
        echo "  $0 read-subs '<srt_file>'           - 读取并格式化字幕内容"
        echo "  $0 cleanup-subs '<dir>'             - 清理字幕临时文件"
        echo ""
        echo "缩略图质量选项（YouTube）：default, mq, hq, sd, maxres"
        echo "字幕语言默认：zh-Hans,zh,en"
        ;;
esac
