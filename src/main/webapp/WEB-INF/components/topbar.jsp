<%@ page import="com.DynamicPic.model.User" %>
<%
    User _tbUser = (User) session.getAttribute("user");
    String _tbCtx  = request.getContextPath();
    String _tbTitle = (String) request.getAttribute("pageTitle");
    String _tbSub   = (String) request.getAttribute("pageSub");
    if (_tbTitle == null) _tbTitle = "DynamicPic";
    if (_tbSub   == null) _tbSub   = "Media Hub";
%>
<header class="topbar">
    <div class="topbar-left">
        <div class="topbar-title"><%= _tbTitle %></div>
        <div class="topbar-sub"><%= _tbSub %></div>
    </div>
    <div class="topbar-right">
        <input type="text" class="tb-search" placeholder="Search…" id="globalSearch" oninput="handleSearch(this.value)">
        <a href="<%= _tbCtx %>/upload"  class="tb-icon" title="Upload"><i class="bi bi-cloud-upload"></i></a>
        <a href="<%= _tbCtx %>/profile" class="tb-icon" title="Profile"><i class="bi bi-person"></i></a>
        <a href="<%= _tbCtx %>/logout"  class="tb-icon" title="Logout"><i class="bi bi-box-arrow-right"></i></a>
    </div>
</header>
<script>
function handleSearch(val) { /* page-specific search can override this */ }
</script>
