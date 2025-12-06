\
#!/usr/bin/env bash
# SyMoNeuRaL "Under Construction" Placeholder Page

set -e

if [ "$(id -u)" -ne 0 ]; then
  echo "ERROR: Run this script with sudo."
  exit 1
fi

WEB_ROOT="/var/www"
INDEX_FILE="$WEB_ROOT/index.html"

echo ">> Creating SyMoNeuRaL placeholder at $INDEX_FILE ..."
mkdir -p "$WEB_ROOT"

cat >"$INDEX_FILE" <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>SyMoNeuRaL - Under Construction</title>
  <style>
    body {
      background: #020617;
      color: #e5e7eb;
      font-family: system-ui, sans-serif;
      display: flex;
      align-items: center;
      justify-content: center;
      height: 100vh;
      margin: 0;
    }
    .card {
      background: radial-gradient(circle at top, #1f2937, #020617);
      padding: 40px 50px;
      border-radius: 20px;
      text-align: center;
      box-shadow: 0 24px 60px rgba(0,0,0,0.7);
      border: 1px solid rgba(255,255,255,0.1);
    }
    h1 {
      color: #a5b4fc;
      margin: 0 0 10px;
      font-size: 32px;
    }
    h2 {
      color: #e5e7eb;
      margin: 0 0 20px;
      font-size: 18px;
      font-weight: 500;
    }
    p {
      color: #9ca3af;
      margin: 5px 0;
    }
  </style>
</head>
<body>
  <div class="card">
    <h1>SyMoNeuRaL</h1>
    <h2>Under Construction</h2>
    <p>Your offline-first AI control panel is coming online soon.</p>
    <p>Symon is preparing the system…</p>
  </div>
</body>
</html>
EOF

echo ">> Placeholder page created."
