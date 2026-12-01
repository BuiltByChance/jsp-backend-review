# 08 · 从 WAR 调试到生成的 Servlet

当 Maven 显示打包成功，接下来还要回答三个问题：包里装了什么，容器把它部署到哪里，Jasper 是否真正执行了目标页面。本章依次用 WAR 目录、HTTP 响应和生成文件给出证据。

## 实验一　检查编译依赖和运行依赖

在仓库根目录执行。已按 README 启动服务时可以直接执行后两条。

```sh
mvn package
jar tf target/jsp-review.war
javap -classpath target/classes study.jsp.mvc.NoteServlet
```

| 在 WAR 中定位 | 应当看到什么 | 工程含义 |
| --- | --- | --- |
| `WEB-INF/classes/study/jsp/mvc/NoteServlet.class` | 编译后的控制器 | `javap` 输出的父类是 `jakarta.servlet.http.HttpServlet`，可据此核对项目使用的 API 命名空间。 |
| `WEB-INF/mvc/note.jsp` | 交接表单的视图源码 | 打包后仍是模板，由 Jasper 翻译、编译并执行。 |
| `WEB-INF/lib/` | `jakarta.servlet.jsp.jstl-api-3.0.2.jar` 和 `jakarta.servlet.jsp.jstl-3.0.1.jar` | Tags 的 API 和实现随应用交付。Servlet、JSP、EL API 在 POM 中设为 `provided`，运行时由 Tomcat 提供。 |
| `WEB-INF/jobs.tld` | 自定义标签和 EL 函数的声明 | 与 `WEB-INF/classes/study/jsp/tags/ElapsedTag.class` 一起部署。 |

Tomcat 9 上常见的 Java EE 工程引用 `javax.servlet.*`，Tomcat 10 系列使用 `jakarta.servlet.*`。接手老 WAR 时，可以像上面一样先检查编译后的类签名，再检查第三方标签、过滤器及其依赖的 API 版本。Java SE 自带的包有自己的兼容规则。[Tomcat 迁移指南](https://tomcat.apache.org/migration-10.html) · [Maven 依赖作用域](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html#Dependency_Scope) · [本项目 POM](../pom.xml)

## 实验二　同一份视图，从外部访问和由控制器访问

应用归档名为 `jsp-review.war`，本项目的 Tomcat 部署将它映射到上下文路径 `/jsp-review`。URL 接下来才是应用内的资源路径。启动服务后执行以下命令，Windows PowerShell 5.1 请用 `curl.exe`。[Tomcat 标准目录与部署](https://tomcat.apache.org/tomcat-10.1-doc/appdev/deployment.html)

```sh
curl -i http://localhost:8080/jsp-review/
curl -i http://localhost:8080/jsp-review/WEB-INF/mvc/note.jsp
curl -i http://localhost:8080/jsp-review/mvc/note
```

三次状态依次是 **200、404、200**。第一条确认上下文已启动。第二条确认容器保护了 `WEB-INF`。第三条由 Servlet 在应用内转发，响应中出现“交接备注”。同一个内部视图在这两个入口上的结果可以帮你区分 URL 拼错、应用部署失败和视图可见性问题。[Servlet 6.0 §9、§10.5](https://jakarta.ee/specifications/servlet/6.0/) · [第 5 章的请求轨迹](05-mvc.md)

## 实验三　从页面追到生成文件

服务运行时先请求一次 `http://localhost:8080/jsp-review/tags/elapsed.jspx`。然后在项目根目录执行下面的跨平台命令，用 Python 的递归匹配定位 Jasper 的生成物。

```sh
python -c "from pathlib import Path; print(*Path('target/tomcat-base/work').rglob('elapsed_jspx.*'), sep='\n')"
```

在本项目配置下能看到 `elapsed_jspx.java` 和 `elapsed_jspx.class`。打开 Java 文件查找 `_jspService` 和 `ElapsedTag`，再与[原始 JSP 文档](../src/main/webapp/tags/elapsed.jspx) 同屏对照。页面翻译或 Java 编译出错时，Tomcat 日志能给出 JSP 位置或相关生成类名。若首页返回 200、某个模板才返回 500，就沿该模板的标签 URI、TLD 声明、类路径和运行时异常逐项定位。生成源码的目录与是否保留源码是 Jasper 的实现和配置细节。[Jasper 配置与工作目录](https://tomcat.apache.org/tomcat-10.1-doc/jasper-howto.html)

**自测。** 为什么仅运行 `mvn package` 还无法证明每个 JSP 都能打开？在本项目中 Maven 编译 Java 类并装配 WAR，各页面还需要在容器里完成翻译和请求处理。按 [README](../README.md) 运行 HTTP 检查，才能把这段流程也覆盖到。

[上一章 · Java 标签与函数](07-java-tags.md) · [回目录](../README.md)
