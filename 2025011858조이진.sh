#!/bin/bash

# 1. 사용자 입력 인자 처리 (매개변수 기본값 할당)
# $1이 비어있으면 현재 디렉터리(.), $2가 비어있으면 30일
TARGET_DIR="${1:-.}"
DAYS="${2:-30}"

# 2. 백업 디렉터리 설정 (스크립트 내에서 지정하라는 조건 충족)
BACKUP_DIR="$HOME/backup_archive"

# 백업 디렉터리가 없으면 쿨하게 만들어줌
if [ ! -d "$BACKUP_DIR" ]; then
    mkdir -p "$BACKUP_DIR"
fi

# 대상 디렉터리가 실제로 존재하는지 체크 (에러 방지용)
if [ ! -d "$TARGET_DIR" ]; then
    echo "🚨 에러: '$TARGET_DIR' 디렉터리를 찾을 수 없어!"
    exit 1
fi

# 백업 파일명 설정 (현재 시간 기준으로 안 겹치게)
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/backup_${TIMESTAMP}.tar.gz"

# 3. 일정 기간 지난 파일 찾기 + 4. 압축 및 백업 이동 + 5. 원본 삭제
# 파일이 하나도 없으면 tar가 에러 뱉으니까, 먼저 파일이 있는지 검사!
FILE_COUNT=$(find "$TARGET_DIR" -maxdepth 1 -type f -mtime +"$DAYS" 2>/dev/null | wc -l)

if [ "$FILE_COUNT" -eq 0 ]; then
    echo "😎 '$TARGET_DIR'에 $DAYS일 지난 파일이 없네. 백업 패스!"
    exit 0
fi

# -print0와 --null -T - 조합으로 공백 있는 파일명도 안전하게 처리해
# --remove-files 옵션으로 압축 성공하면 원본 싹 날려버림 (과제 조건!)
find "$TARGET_DIR" -maxdepth 1 -type f -mtime +"$DAYS" -print0 | tar -czvf "$BACKUP_FILE" --null -T - --remove-files

echo "✅ 백업 완료! 저장된 위치: $BACKUP_FILE"