<%@ page import="com.DynamicPic.model.User" %>
<%
    User _sbUser = (User) session.getAttribute("user");
    String _sbRole = _sbUser == null ? "" : (_sbUser.getRole() == null ? "" : _sbUser.getRole().trim());
    boolean _sbAdmin = "admin".equalsIgnoreCase(_sbRole);
    String _ctx = request.getContextPath();
    String _path = request.getServletPath();
    String _sbInit = "";
    if (_sbUser != null) {
        if (_sbUser.getFirstName() != null && !_sbUser.getFirstName().isEmpty()) _sbInit += _sbUser.getFirstName().charAt(0);
        if (_sbUser.getLastName()  != null && !_sbUser.getLastName().isEmpty())  _sbInit += _sbUser.getLastName().charAt(0);
        if (_sbInit.isEmpty()) _sbInit = "U";
    }
%>
<aside class="sidebar">
    <div class="sidebar-logo">DynamicPic<span>Media Hub</span></div>

    <ul class="nav-list">
        <li class="nav-section">Main</li>
        <li><a href="<%= _ctx %>/gallery"  class="<%= "/gallery".equals(_path)  ? "active" : "" %>"><i class="bi bi-images"></i> Gallery</a></li>
        <li><a href="<%= _ctx %>/albums"   class="<%= "/albums".equals(_path)   ? "active" : "" %>"><i class="bi bi-folder2"></i> Albums</a></li>
        <li><a href="<%= _ctx %>/upload"   class="<%= "/upload".equals(_path)   ? "active" : "" %>"><i class="bi bi-cloud-upload"></i> Upload</a></li>
        <li><a href="<%= _ctx %>/explore"  class="<%= "/explore".equals(_path)  ? "active" : "" %>"><i class="bi bi-compass"></i> Explore</a></li>

        <% if (_sbAdmin) { %>
        <li class="nav-section">Admin</li>
        <li><a href="<%= _ctx %>/admin/dashboard" class="<%= "/admin/dashboard".equals(_path) ? "active" : "" %>"><i class="bi bi-shield-lock"></i> Dashboard</a></li>
        <li><a href="<%= _ctx %>/admin/audit-log" class="<%= "/admin/audit-log".equals(_path) ? "active" : "" %>"><i class="bi bi-journal-text"></i> Audit Log</a></li>
        <% } %>

        <li class="nav-section">Account</li>
        <li><a href="<%= _ctx %>/profile"  class="<%= "/profile".equals(_path)  ? "active" : "" %>"><i class="bi bi-person-circle"></i> Profile</a></li>
        <li><a href="<%= _ctx %>/logout"><i class="bi bi-box-arrow-right"></i> Logout</a></li>
    </ul>

    <% if (_sbUser != null) { %>
    <div class="sidebar-footer">
        <a href="<%= _ctx %>/profile" class="user-pill">
            <div class="u-avatar <%= _sbAdmin ? "admin" : "" %>"><%= _sbInit.toUpperCase() %></div>
            <div>
                <div class="u-name"><%= _sbUser.getFirstName() %> <%= _sbUser.getLastName() %></div>
                <div class="u-role"><%= _sbRole.isEmpty() ? "user" : _sbRole %></div>
            </div>
        </a>
    </div>
    <% } %>
</aside>
