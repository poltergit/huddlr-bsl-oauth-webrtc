#!/bin/sh
cat > config.bzg <<EOF
var googleClientId = "$GOOGLE_CLIENT_ID";
var googleClientSecret = "$GOOGLE_CLIENT_SECRET";
var githubClientId = "$GITHUB_CLIENT_ID";
var githubClientSecret = "$GITHUB_CLIENT_SECRET";
var baseUrl = "$BASE_URL";
var googleRedirectUri = "$BASE_URL/google-callback";
var githubRedirectUri = "$BASE_URL/github-callback";
var certificatePath = "";
var privateKeyPath = "";
var port = ${PORT:-10000};
var useTLS = 0;
var turnUrls = "$TURN_URLS";
var turnUser = "$TURN_USER";
var turnPass = "$TURN_PASS";
EOF
exec bzg run