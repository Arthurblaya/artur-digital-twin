proxy_buffering off;
proxy_cache off;

# Location headers replace the shared server headers, including SAMEORIGIN.
proxy_hide_header X-Frame-Options;
add_header Content-Security-Policy "frame-ancestors https://arturblaya.com https://www.arturblaya.com" always;
add_header Strict-Transport-Security "max-age=15552000" always;
add_header X-Content-Type-Options nosniff always;
add_header Referrer-Policy strict-origin-when-cross-origin always;
