# JSP 后端开发复习笔记

从一次 HTTP 请求出发，跟着数据经过 Servlet、作用域、表达式和标签，直到 JSP 写出响应。八章共用一个可运行的 WAR。每章都给出源码、实验步骤和可观察的结果，覆盖首次编译、空订单、中文表单、重定向以及错误分派。

## 运行第一个实验

准备 **JDK 17、Maven 3.9.x**，确认 `mvn -version` 显示的 Java 主版本是 17。首次运行需要联网下载 Maven 依赖和 Tomcat。执行自动检查另需 Python 3.8 或以上版本，只使用标准库。

```sh
git clone https://github.com/BuiltByChance/jsp-backend-review.git
cd jsp-backend-review
mvn clean package cargo:run
```

保持终端运行，浏览器打开 [本地实验目录](http://localhost:8080/jsp-review/)。先试一个容易猜错的例子：请求里同时有两个 `sku` 参数，Servlet 又设置了一个同名属性。下面这条命令的响应应同时出现 `query=WEB`、`all=WEB,APP` 和 `model=MODEL-PEN`。Windows PowerShell 5.1 中将 `curl` 写为 `curl.exe`。

```sh
curl -sS "http://localhost:8080/jsp-review/views/el?sku=WEB&sku=APP"
```

在第二个终端进入仓库目录，运行整套检查。脚本真实发送 GET 和 POST，保留会话 Cookie，并核对状态码、响应头和正文。通过时末行显示 `PASS` 及实际请求数。会话隔离、空列表和预设错误响应都在检查范围内。[检查入口](checks/verify.py) · [GitHub Actions 运行记录](https://github.com/BuiltByChance/jsp-backend-review/actions/workflows/examples.yml)

```sh
python checks/verify.py http://127.0.0.1:8080/jsp-review
```

macOS 或 Linux 上可使用 `python3`。如 8080 已占用，可用 `mvn "-Dcargo.servlet.port=8081" clean package cargo:run` 启动，并把浏览器地址和检查命令中的端口一同改为 8081。结束实验后在运行容器的终端按 Ctrl+C。已有 Tomcat 10.1 的开发环境也可以部署 `mvn clean package` 生成的 `target/jsp-review.war`。

## 复习目录

| 章节 | 要能解释的问题 | 动手核对 |
| --- | --- | --- |
| [01 · JSP 运行机制](docs/01-runtime.md) | 指令、声明、脚本和表达式各在什么时候生效？并发请求会共享哪些状态？ | 连续请求两次，找到 Jasper 生成的 Java，并查看隐式对象。 |
| [02 · 包含、转发与 JavaBean](docs/02-actions.md) | 片段能读到调用页的局部变量吗？同一个 request 中的 Bean 会初始化几次？ | 对照两种 include，在 forward 的响应里寻找调用页的标记。 |
| [03 · 作用域与 EL](docs/03-el-scopes.md) | 同名参数、属性和 Bean 属性分别从哪里取值？ | 带上或移除 Cookie，预测被包含页依次命中哪一层作用域。 |
| [04 · 标准标签与标签文件](docs/04-tags.md) | 怎样渲染空订单、格式化金额，并正确生成含用户文本的链接？ | 切换订单数据，对比 HTML 正文与 URL 中的 `A&B`。 |
| [05 · Servlet、JSP 与会话](docs/05-mvc.md) | 为什么预览可以用 request，而保存后刷新回执仍能看到备注？ | 提交中文表单，对比 forward 和 POST → 303 → GET。 |
| [06 · 错误分派与输出编码](docs/06-errors.md) | 两个 410 都会进入错误页吗？浏览器如何把尖括号显示成文本？ | 对照 `sendError`、`setStatus` 和 JSP 页面级 500，并查看原始 HTML。 |
| [07 · Java 自定义标签与 EL 函数](docs/07-java-tags.md) | TLD 如何把 JSP 的名字连到 Java 方法？ | 在同一份 JSPX 页面上，把 125 秒和 7 秒分别格式化两次。 |
| [08 · WAR 部署与排查](docs/08-deployment.md) | 打包通过后，还需检查哪些运行时证据？ | 用 `jar tf`、`javap`、HTTP 响应和 Jasper 工作目录逐层定位。 |

第一轮按顺序走通八章。第二轮遮住“预期结果”，每次只改一个条件，例如去掉 Cookie、清空列表、把“预览”改成“保存”。遇到和预测不同的结果，先记录**请求方法、状态码、属性所在的作用域**，再打开该章链接的两端源码。

## 版本与官方资料

本项目选用 Jakarta EE 10 的 Web 技术组合。Tomcat **10.1.62** 提供 Servlet **6.0**、Pages **3.1** 和 EL **5.0**。应用携带 Jakarta Tags **3.0** 的 API 与实现，具体制品版本固定在 POM。阅读 Tomcat 9 的旧项目时，注意其 Servlet/JSP 包名使用 `javax.*`。Tomcat 11 对应 Pages 4.0，查规范时应与运行容器对齐。[Tomcat 官方兼容矩阵](https://tomcat.apache.org/whichversion.html) · [项目 POM](pom.xml)

| 查什么 | 官方入口 |
| --- | --- |
| 翻译、指令、标准动作、标签生命周期 | [Jakarta Server Pages 3.1 规范全文](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1.html) |
| 请求、会话、分派、WAR 目录 | [Jakarta Servlet 6.0](https://jakarta.ee/specifications/servlet/6.0/) |
| 名称解析、类型转换、运算符 | [Jakarta Expression Language 5.0](https://jakarta.ee/specifications/expression-language/5.0/) |
| JSTL 标签属性、默认值与函数 | [Jakarta Tags 3.0 标签参考](https://jakarta.ee/specifications/tags/3.0/tagdocs/overview-summary.html) |
| Jasper 生成源码、编译与调试参数 | [Tomcat 10.1 Jasper 指南](https://tomcat.apache.org/tomcat-10.1-doc/jasper-howto.html) |
