<%@ page pageEncoding="UTF-8" contentType="text/plain; charset=UTF-8" session="false" %>
<%!
    private String phase;

    @Override
    public void jspInit() {
        phase = "ready";
        getServletContext().log("mechanics/lifecycle initialized");
    }

    @Override
    public void jspDestroy() {
        getServletContext().log("mechanics/lifecycle destroyed");
    }
%>
<%-- A fresh local variable for each call of the generated service method. --%>
<%
    int localVisits = 0;
    localVisits++;
%>
lesson=生命周期
phase=<%= phase %>
localVisits=<%= localVisits %>
