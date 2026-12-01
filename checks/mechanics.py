"""HTTP observations for the JSP runtime and standard-action exercises."""


def run(check):
    for _ in range(2):
        headers, _ = check("mechanics/lifecycle.jsp", "lesson=生命周期", "phase=ready", "localVisits=1")
        media_type = headers["Content-Type"].lower().replace(" ", "")
        assert media_type == "text/plain;charset=utf-8", media_type
    check(
        "mechanics/objects.jsp",
        "method=GET", "encoding=UTF-8", "pageAttribute=page-only",
        "sessionAttached=true", "configOwnsApplication=true", "pageIsThis=true",
        "writer=JspWriter",
    )
    check("mechanics/error-demo.jsp", "result=ok")
    check("mechanics/error-demo.jsp?fail=on", "result=handled", "hasException=true", status=500)
    check(
        "mechanics/include.jsp?channel=caller",
        "staticLocal=same-unit", "staticPage=caller-page", "dynamicPageEmpty=true",
        "dynamicTicket=R-17", "dynamicChannel=component", "callerChannel=caller",
        "callerPage=caller-page",
    )
    check("mechanics/include.jsp", "dynamicChannel=component", "callerChannel=absent")
    _, receipt = check("mechanics/forward.jsp", "target=receipt", "ticket=R-17", "channel=forward")
    assert "caller-buffer-before-forward" not in receipt, receipt
    assert "caller-text-after-forward" not in receipt, receipt
    check("mechanics/bean.jsp", "firstQuantity=3", "reusedQuantity=3")
