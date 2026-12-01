def run(check):
    check("views/scope?skipRequest=yes", "request=(unset)", "session=(unset)",
          "included=APPLICATION")
    check("views/scope?remember=yes", "lookup=PAGE", "page=PAGE", "request=REQUEST",
          "session=SESSION", "application=APPLICATION", "included=REQUEST")
    check("views/scope?skipRequest=yes", "request=(unset)", "session=SESSION", "included=SESSION")
    check("views/el?sku=WEB&sku=APP", "method=GET", "query=WEB", "all=WEB,APP",
          "model=MODEL-PEN", "firstSku=PEN", "secondQty=1", "minQty=3", "nextQty=4",
          "linesEmpty=false", "filterEmpty=true")
    check("views/el?filter=%20", "query=(unset)", "filterEmpty=false")
    check("views/tags?note=A%26B", "<h2>订单明细</h2>", "行数=2",
          "#1 PEN × 2 = 25.00", "#2 BOOK × 1 = 8.00", "请核对多行商品",
          "<h2>订单备注</h2>", "备注=A&amp;B", "sku=PEN&amp;filter=A%26B")
    _, empty_order = check("views/tags?empty=yes", "行数=0", "暂无订单行", "备注=（未提供）")
    if "请核对多行商品" in empty_order or "#1 PEN" in empty_order:
        raise AssertionError("空订单仍然显示了多行提示或明细")
    if empty_order.count("<section>") != 2:
        raise AssertionError("空订单应保留明细和备注两个面板")
    check("views/tags?note=", "备注=</p>")
