<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    response.setHeader("Cache-Control","no-cache,no-store,must-revalidate");
    response.setHeader("Pragma","no-cache");
    response.setDateHeader("Expires",0);
    String fpMsg  = (String) request.getAttribute("message");
    String fpErr  = (String) request.getAttribute("error");
    String fpCode = (String) request.getAttribute("generatedCode");
    String fpEmail= (String) request.getAttribute("email");
    Object sessCode = session.getAttribute("resetCode");
    boolean hasReset = sessCode != null;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reset Password — DynamicPic</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/main.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { overflow:auto; display:flex; align-items:center; justify-content:center; min-height:100vh; background:var(--bg); }
        .fp-wrap {
            width:100%; max-width:460px; margin:40px auto; padding:0 20px;
        }
        .fp-card {
            background:var(--surface); border:1px solid var(--border);
            border-radius:16px; padding:40px; box-shadow:0 8px 32px rgba(0,0,0,0.07);
        }
        .fp-icon {
            width:56px; height:56px; border-radius:14px;
            background:var(--accent-light); display:flex; align-items:center;
            justify-content:center; font-size:24px; color:var(--accent); margin-bottom:20px;
        }
        .fp-card h2 { font-size:26px; margin-bottom:6px; }
        .fp-card p  { color:var(--text-2); font-size:14px; margin-bottom:24px; }
        .form-group { margin-bottom:14px; }
        .form-group label {
            display:block; font-size:11px; font-weight:700; text-transform:uppercase;
            letter-spacing:0.6px; color:var(--text-2); margin-bottom:6px;
        }
        .input-wrap { position:relative; }
        .input-wrap i {
            position:absolute; left:12px; top:50%; transform:translateY(-50%);
            color:var(--text-3); font-size:15px; pointer-events:none;
        }
        .input-wrap .form-control { padding-left:38px; width:100%; }
        .btn-primary-full {
            width:100%; padding:12px; font-size:14px; font-weight:700;
            background:var(--accent); color:#fff; border:none; border-radius:10px;
            cursor:pointer; transition:all 0.18s; display:flex; align-items:center;
            justify-content:center; gap:8px; margin-top:6px;
        }
        .btn-primary-full:hover { background:var(--accent-text); transform:translateY(-1px); }
        .code-box {
            background:var(--accent-light); border:1px solid #c7d2fe;
            border-radius:10px; padding:14px 16px; margin:16px 0;
            display:flex; align-items:center; gap:10px;
        }
        .code-value {
            font-size:22px; font-weight:800; color:var(--accent); letter-spacing:4px;
        }
        .code-note { font-size:12px; color:var(--text-3); margin-top:4px; }
        .divider { height:1px; background:var(--border); margin:24px 0; }
        .back-link {
            display:inline-flex; align-items:center; gap:5px;
            color:var(--text-3); font-size:13px; text-decoration:none; margin-top:20px;
        }
        .back-link:hover { color:var(--accent); text-decoration:none; }
    </style>
</head>
<body>
<div class="fp-wrap">
    <div class="fp-card">
        <div class="fp-icon"><i class="bi bi-key"></i></div>
        <h2>Forgot your password?</h2>
        <p>Enter your email and we'll generate a one-time reset code (valid 5 minutes).</p>

        <% if (fpMsg != null) { %>
            <div class="alert alert-success"><i class="bi bi-check-circle-fill"></i> <%= fpMsg %></div>
        <% } %>
        <% if (fpErr != null) { %>
            <div class="alert alert-danger"><i class="bi bi-exclamation-triangle-fill"></i> <%= fpErr %></div>
        <% } %>

        <!-- Step 1: request code -->
        <form action="${pageContext.request.contextPath}/forgot-password" method="post">
            <input type="hidden" name="action" value="request">
            <div class="form-group">
                <label>Email Address</label>
                <div class="input-wrap">
                    <i class="bi bi-envelope"></i>
                    <input type="email" name="email" class="form-control"
                           value="<%= fpEmail != null ? fpEmail : "" %>"
                           placeholder="you@example.com" required>
                </div>
            </div>
            <button type="submit" class="btn-primary-full">
                <i class="bi bi-send"></i> Send Reset Code
            </button>
        </form>

        <!-- Step 2: enter code + new password (shown when code exists) -->
        <% if (fpCode != null || hasReset) { %>
        <div class="divider"></div>

        <% if (fpCode != null) { %>
        <div class="code-box">
            <i class="bi bi-shield-lock" style="font-size:22px; color:var(--accent); flex-shrink:0;"></i>
            <div>
                <div class="code-value"><%= fpCode %></div>
                <div class="code-note">Demo mode: code shown here. Expires in 5 minutes.</div>
            </div>
        </div>
        <% } %>

        <form action="${pageContext.request.contextPath}/forgot-password" method="post">
            <input type="hidden" name="action" value="reset">
            <div class="form-group">
                <label>Reset Code</label>
                <div class="input-wrap">
                    <i class="bi bi-123"></i>
                    <input type="text" name="code" class="form-control" placeholder="6-digit code" required maxlength="6">
                </div>
            </div>
            <div class="form-group">
                <label>New Password</label>
                <div class="input-wrap">
                    <i class="bi bi-lock"></i>
                    <input type="password" name="newPassword" class="form-control" placeholder="At least 6 characters" required minlength="6">
                </div>
            </div>
            <div class="form-group">
                <label>Confirm Password</label>
                <div class="input-wrap">
                    <i class="bi bi-lock-fill"></i>
                    <input type="password" name="confirmPassword" class="form-control" placeholder="Repeat password" required>
                </div>
            </div>
            <button type="submit" class="btn-primary-full" style="background:#10b981;">
                <i class="bi bi-check2-circle"></i> Update Password
            </button>
        </form>
        <% } %>

        <a href="${pageContext.request.contextPath}/login" class="back-link">
            <i class="bi bi-arrow-left"></i> Back to sign in
        </a>
    </div>
</div>
</body>
</html>
