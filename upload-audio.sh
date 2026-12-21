#!/bin/sh
# 교재 듣기 파일(mp3)과 자막(json)을 서버에 올린다(사이트의 /api/audio, 비밀번호 필요). 교재 내용이라 git 에 넣지 않는다(book/).
# 사용: ./upload-audio.sh            book/ 의 mp3 와 자막을 전부
#       ./upload-audio.sh json       자막만(새 단원 자막을 만들었을 때)
#       QUIZ_URL=http://localhost:5080 ./upload-audio.sh   내 컴퓨터 서버로
dir=$(dirname "$0")/book
ext=${1:-*}
url=${QUIZ_URL:-https://h-jin.store}
pw=${QUIZ_PASSWORD:-}
[ -n "$pw" ] || { printf '학습지 비밀번호: '; stty -echo; read -r pw; stty echo; echo; }
for f in "$dir"/Track[0-9][0-9][0-9].$ext; do
  code=$(curl -s -o /dev/null -w '%{http_code}' -u "me:$pw" -T "$f" "$url/api/audio/$(basename "$f")")
  echo "$(basename "$f") $code"
  [ "$code" = 200 ] || { echo "멈춤: 401 은 비밀번호, 413 은 파일 크기(앞단 nginx 한도), 404 는 아직 배포 전"; exit 1; }
done
echo "다 올렸습니다."
