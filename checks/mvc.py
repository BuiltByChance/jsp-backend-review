from urllib.parse import urlsplit


def run(check):
    check("mvc/note", "交接备注", "<code>FORWARD</code>")
    check("WEB-INF/mvc/note.jsp", status=404)
    headers, preview = check(
        "mvc/note",
        '<p id="preview">值班&lt;A&gt;&amp;B</p>',
        "<code>FORWARD</code>",
        method="POST",
        data={"action": "preview", "text": "值班<A>&B"},
    )
    assert "charset=utf-8" in headers["Content-Type"].lower().replace(" ", "")
    assert "值班<A>&B" not in preview
    check(
        "mvc/note", "备注须为 1 至 80 个字符", "<code>FORWARD</code>",
        status=400, method="POST", data={"action": "save", "text": " "},
    )
    check(
        "mvc/note", "备注须为 1 至 80 个字符", status=400,
        method="POST", data={"action": "save", "text": "字" * 81},
    )
    check("mvc/receipt", "尚未保存", "已结束")
    headers, _ = check(
        "mvc/note", status=303, method="POST",
        data={"action": "save", "text": "数据库交接"}, follow=False,
    )
    location = urlsplit(headers["Location"])
    assert location.path.endswith("/mvc/receipt") and not location.query
    for _ in range(2):
        check("mvc/receipt", "<dd>GET</dd>", "<dd>已结束</dd>", "<dd>数据库交接</dd>")
    check("mvc/report.jsp", "交接报表已就绪")
    _, body = check(
        "mvc/report.jsp?mode=demo", "报表暂不可用", "<code>500</code>",
        "<code>true</code>", status=500,
    )
    assert "demo-report-details" not in body
    check("mvc/retired", "归档入口已停用", "<code>410</code>", "<code>ERROR</code>", status=410)
    check("mvc/retired?reply=plain", "Servlet 直接响应", status=410)
