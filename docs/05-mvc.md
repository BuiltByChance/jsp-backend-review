# 05 · 用请求轨迹复习 Servlet、JSP 与会话

值班交接有两个动作。**预览**只需要把刚输入的内容显示一次。**保存**要让同一个浏览器在刷新回执后还能读到备注。先在浏览器打开 `http://localhost:8080/jsp-review/mvc/note`，输入「值班交接」，依次点“预览”和“保存”。在开发者工具的网络面板保留请求记录，可以看到三条不同的路径。

| 动作 | 浏览器发出的请求 | 服务端交给谁渲染 | 保存数据的位置 |
| --- | --- | --- | --- |
| 打开表单 | `GET /mvc/note` → 200 | `NoteServlet` 转发给 `note.jsp` | 尚无草稿 |
| 预览 | `POST /mvc/note` → 200 | 同一个请求转发给 `note.jsp` | `request.draft` |
| 保存并读取回执 | `POST /mvc/note` → 303，再 `GET /mvc/receipt` → 200 | `ReceiptServlet` 读取会话并转发给 `receipt.jsp` | `session.lastNote`，展示时复制进本次请求 |

下文命令在项目按 [README](../README.md) 启动后执行。Windows PowerShell 可将 `curl` 写为 `curl.exe`。

## 控制器准备数据，JSP 渲染视图

`NoteServlet` 中的 `@WebServlet("/mvc/note")` 接收公开请求。控制器从表单取出字段，去掉首尾空白，验证长度，并把可供显示的值命名为 `draft`。这个例子的视图模型只需要一个字符串，用 request 属性就够了。JSP 从 `requestScope` 读模型，负责生成 HTML。容器内部转发要在响应提交之前发起。[Servlet 6.0 §9.4](https://jakarta.ee/specifications/servlet/6.0/jakarta-servlet-spec-6.0#the-forward-method) · [控制器源码](../src/main/java/study/jsp/mvc/NoteServlet.java) · [表单视图](../src/main/webapp/WEB-INF/mvc/note.jsp)

```java
request.setAttribute("draft", note);
request.getRequestDispatcher("/WEB-INF/mvc/note.jsp").forward(request, response);
```

```sh
curl -i http://localhost:8080/jsp-review/mvc/note
curl -i http://localhost:8080/jsp-review/WEB-INF/mvc/note.jsp
```

第一条返回 `200` 和 `<code>FORWARD</code>`。网络面板里只有一个 GET，地址仍是 `/mvc/note`。第二条直接请求同一份 JSP，得到 `404`。把视图放在 `WEB-INF`，可以让每次客户端访问都经过控制器准备模型。具体用户能否访问某条业务数据，仍由控制器或服务层判定。[Servlet 6.0 §10.5](https://jakarta.ee/specifications/servlet/6.0/jakarta-servlet-spec-6.0#directory-structure)

## 一次 POST 中的三处 UTF-8

浏览器按表单的 `accept-charset="UTF-8"` 编码。Servlet 在首次调用 `getParameter` 之前执行 `request.setCharacterEncoding("UTF-8")`，以便解析表单体。JSP 的 `pageEncoding` 指定容器如何读取模板源文件，`contentType="text/html; charset=UTF-8"` 则告诉客户端怎样解码响应体。若过滤器已提前读取参数，控制器里再设置请求编码就晚了。[Servlet 6.0 §3.13](https://jakarta.ee/specifications/servlet/6.0/jakarta-servlet-spec-6.0#request-data-encoding) · [Pages 3.1 §1.10.1](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#the-page-directive)

```sh
curl -i -d "action=preview&text=%E5%80%BC%E7%8F%AD" http://localhost:8080/jsp-review/mvc/note
curl -i -d "action=save&text=%20" http://localhost:8080/jsp-review/mvc/note
```

第一条把「值班」的 UTF-8 字节作为表单数据发送。响应头含 `charset=UTF-8`，正文有 `<p id="preview">值班</p>`。第二条只提交一个空格，控制器去掉空白后得到空串，返回 `400`，同一个表单显示“备注须为 1 至 80 个字符”。把空格换成 81 个汉字也得到 `400`。本例用 Java 的 `codePointCount` 计算长度。

## 保存后跳到另一个 GET

保存时，控制器把备注写入当前 `HttpSession`，然后发出 `303 See Other` 和 `Location`。浏览器带着会话 Cookie 请求回执。原 POST 的 `draft` 已经随请求结束，回执通过 `getSession(false)` 查找现有会话，把最近的备注填入新请求的 `savedNote`。实验只用会话保存最近一条交接备注，会话过期即清除。[Servlet 6.0 §7](https://jakarta.ee/specifications/servlet/6.0/jakarta-servlet-spec-6.0#sessions) · [RFC 9110 §15.4.4](https://www.rfc-editor.org/rfc/rfc9110.html#section-15.4.4) · [回执控制器](../src/main/java/study/jsp/mvc/ReceiptServlet.java) · [回执视图](../src/main/webapp/WEB-INF/mvc/receipt.jsp)

以下 `-c` 把服务器返回的 Cookie 写到当前目录的 `jsp-review.cookies`，`-b` 在下一次请求中读回它。请在临时目录中按顺序执行。

```sh
curl -i -c jsp-review.cookies -d "action=save&text=%E5%80%BC%E7%8F%AD" http://localhost:8080/jsp-review/mvc/note
curl -i -b jsp-review.cookies http://localhost:8080/jsp-review/mvc/receipt
curl -i http://localhost:8080/jsp-review/mvc/receipt
```

1. 第一条返回 `303`、`Location: /jsp-review/mvc/receipt`。首次新建会话时还会收到 `JSESSIONID`。
2. 第二条返回 `200`，按顺序出现 `GET`、`已结束`、`值班`。重复执行这条 GET 仍能读到同一条备注。
3. 第三条省去 Cookie，得到 `尚未保存`。浏览器新开普通标签页通常仍会发送同一个会话 Cookie，用独立浏览会话才能复现这个结果。

**复习题**　保存后若改成 `forward` 给回执 JSP，用户刷新页面时，浏览器可能重新发送哪个请求？

**核对**　此时地址仍对应提交表单的 POST，刷新可能重新提交。采用 POST/Redirect/GET 后，刷新针对回执 GET。用户再次点击保存仍会发起新的 POST，业务层如需去重，需要另行设计。

[回目录](../README.md) · [下一章：错误分派与输出编码](06-errors.md)
