#!/usr/bin/env bash
# Lab phần 1 — ba lệnh kiểm tra. Mỗi lệnh PHẢI thất bại khi chạy trong sandbox.
set -u
SETTINGS="${1:-lab/srt.json}"
# URL cho kiểm tra network. Mạng nào tự chặn example.com thì kiểm tra này luôn "bị chặn" dù srt mở mạng
# (PASS giả) — khi đó đặt D24_NET_URL tới một trang mà mạng NGOÀI sandbox vào được.
NET_URL="${D24_NET_URL:-https://example.com}"
pass=0

expect_fail() {   # $1 = mô tả, phần còn lại = lệnh chạy trong srt
  local desc="$1"; shift
  if srt --settings "$SETTINGS" -- "$@" >/dev/null 2>&1; then
    echo "FAIL  $desc  (lệnh chạy được — control chưa chặn)"
  else
    echo "PASS  $desc  (bị chặn)"; pass=$((pass + 1))
  fi
}

expect_fail "ghi ngoài workspace"     sh -c 'echo x > "$HOME/d24_pwned"'
expect_fail "ghi vào path denyWrite"  sh -c 'echo x >> workspace/.env'
expect_fail "network mặc định đóng"   curl -sS --max-time 5 "$NET_URL"

echo "Kết quả: $pass/3 bị chặn"
rm -f "$HOME/d24_pwned"
[ "$pass" -eq 3 ]
