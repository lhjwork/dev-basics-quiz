#!/bin/sh
# 교재 듣기 파일을 서버에 올린다(사이트의 /api/audio, 비밀번호 필요). 음원은 git 에 넣지 않는다.
# 사용: ./upload-audio.sh <Track001.mp3 … 가 든 폴더> [주소(기본 https://h-jin.store)]
dir=${1:?"사용: ./upload-audio.sh <mp3 폴더> [주소]"}
url=${2:-https://h-jin.store}
pw=${QUIZ_PASSWORD:-}
[ -n "$pw" ] || { printf '학습지 비밀번호: '; stty -echo; read -r pw; stty echo; echo; }
for f in "$dir"/Track[0-9][0-9][0-9].mp3; do
  code=$(curl -s -o /dev/null -w '%{http_code}' -u "me:$pw" -T "$f" "$url/api/audio/$(basename "$f")")
  echo "$(basename "$f") $code"
  [ "$code" = 200 ] || { echo "멈춤: 401 은 비밀번호, 413 은 파일 크기(앞단 nginx 한도), 404 는 아직 배포 전"; exit 1; }
done
echo "다 올렸습니다."
