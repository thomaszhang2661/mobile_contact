#!/usr/bin/env bash
set -euo pipefail

# Script to run the Postman-exported collection endpoints in sequence.
# It will: register -> login -> me -> getall -> post -> delete -> getall -> logout
# Use: bash run_postman_collection.sh

BASE="https://apis.sakibnm.work:3000"
TS=$(date +%s)
NAME="tester${TS}"
EMAIL="tester${TS}@test.dev"
PASS="abc123"

echo "Starting API sequence at $(date)"
echo "Registering user: $EMAIL"
reg=$(curl -k -s -X POST "$BASE/api/auth/register" -d "name=$NAME" -d "email=$EMAIL" -d "password=$PASS")
echo "Register response: $reg"

echo "Logging in"
login=$(curl -k -s -X POST "$BASE/api/auth/login" -d "email=$EMAIL" -d "password=$PASS")
echo "Login response: $login"

# Try extracting token with sed (works for compact JSON). If that fails, fall back to python JSON parsing.
token=$(printf '%s' "$login" | sed -n 's/.*"token"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -z "$token" ]; then
  token=$(printf '%s' "$login" | python3 - <<'PY'
import sys, json
try:
  d=json.load(sys.stdin)
  print(d.get('token') or d.get('x-access-token') or (d.get('data') or {}).get('token') or '')
except Exception:
  sys.stdout.write('')
PY
)
fi

if [ -z "$token" ]; then
  echo "ERROR: token not found after login. Aborting."
  exit 2
fi

echo "TOKEN: ${token}"

echo "== /api/auth/me =="
curl -k -s -X GET "$BASE/api/auth/me" -H "x-access-token: $token" | python3 -m json.tool || true

echo "== GET /api/note/getall =="
curl -k -s -X GET "$BASE/api/note/getall" -H "x-access-token: $token" | python3 -m json.tool || true

echo "== POST /api/note/post =="
post=$(curl -k -s -X POST "$BASE/api/note/post" -H "x-access-token: $token" -d "text=Automated test note $TS")
echo "Post response: $post"

note_id=$(printf '%s' "$post" | sed -n 's/.*"_id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -z "$note_id" ]; then
  note_id=$(printf '%s' "$post" | python3 - <<'PY'
import sys,json
try:
  d=json.load(sys.stdin)
  nid = d.get('_id') or d.get('id') or (d.get('note') or {}).get('_id') or ''
  print(nid)
except Exception:
  sys.stdout.write('')
PY
)
fi

echo "Created note id: $note_id"

if [ -n "$note_id" ]; then
  echo "== DELETE note id=$note_id =="
  curl -k -s -X POST "$BASE/api/note/delete" -H "x-access-token: $token" -d "id=$note_id" | python3 -m json.tool || true
else
  echo "No note id extracted; skipping delete step"
fi

echo "== GET /api/note/getall (after delete) =="
curl -k -s -X GET "$BASE/api/note/getall" -H "x-access-token: $token" | python3 -m json.tool || true

echo "== GET /api/auth/logout =="
curl -k -s -X GET "$BASE/api/auth/logout" -H "x-access-token: $token" || true

echo "Finished API sequence at $(date)"
