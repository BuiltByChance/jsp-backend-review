"""Run the chapter examples over HTTP against a running jsp-review deployment."""

import argparse
from http.cookiejar import CookieJar
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import HTTPCookieProcessor, HTTPRedirectHandler, Request, build_opener

import mechanics
import mvc
import views


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def verify(base):
    cookies = CookieJar()
    direct = build_opener(HTTPCookieProcessor(cookies), NoRedirect())
    redirecting = build_opener(HTTPCookieProcessor(cookies))
    count = 0

    def check(path, *expected, status=200, method="GET", data=None, follow=False):
        nonlocal count
        payload = urlencode(data).encode("ascii") if data is not None else None
        req = Request(base.rstrip("/") + "/" + path, data=payload, method=method)
        client = redirecting if follow else direct
        try:
            response = client.open(req, timeout=30)
        except HTTPError as error:
            response = error
        with response:
            body = response.read().decode(response.headers.get_content_charset() or "utf-8")
            if response.status != status:
                raise AssertionError(f"{method} {path}: expected HTTP {status}, got {response.status}\n{body[:900]}")
            for snippet in expected:
                if snippet not in body:
                    raise AssertionError(f"{method} {path}: missing {snippet!r}\n{body[:900]}")
            count += 1
            print(f"  {response.status}  {method:4} {path or '/'}", flush=True)
            return response.headers, body

    check("", "JSP 复习实验")
    for title, chapter in [("运行机制与标准动作", mechanics), ("EL、作用域与标签", views),
                           ("MVC 与错误处理", mvc)]:
        print(title)
        chapter.run(check)
    print("新客户端访问已有会话的回执地址")
    cookies.clear()
    check("mvc/receipt", "尚未保存", "已结束")
    print("Java 标签与 EL 函数")
    check("tags/elapsed.jspx", "handler=2:05", "function=2:05")
    check("tags/elapsed.jspx?sample=short", "handler=0:07", "function=0:07")
    print(f"PASS · {count} HTTP checks")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base", nargs="?", default="http://localhost:8080/jsp-review")
    try:
        verify(parser.parse_args().base)
    except URLError as error:
        raise SystemExit(f"Connection failed: {error.reason}. Start Tomcat and check the base URL.")
