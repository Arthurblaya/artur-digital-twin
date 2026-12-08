if ($uri = /) {
    return 302 /public-dashboards/6c96c233392848199f87c4ef223e450b;
}
if ($uri !~ "^/(public/|public-dashboards/|api/public/dashboards/)") {
    return 404;
}
