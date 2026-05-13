<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    response.setHeader("Cache-Control","no-cache,no-store,must-revalidate");
    response.setHeader("Pragma","no-cache");
    response.setDateHeader("Expires",0);
    String loginError   = (String) request.getAttribute("error");
    String loginSuccess = request.getParameter("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In — DynamicPic</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/main.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { overflow: auto; display: block; }
        .auth-body { min-height: 100vh; }

        .auth-left {
            background: linear-gradient(145deg, #3730a3 0%, #4f46e5 50%, #6366f1 100%);
        }

        .auth-left-inner {
            position: relative; z-index: 1;
            display: flex; flex-direction: column;
            align-items: center; justify-content: center;
            height: 100%; gap: 20px; text-align: center; padding: 48px;
        }

        .left-brand-icon {
            width: 80px; height: 80px; border-radius: 22px;
            background: rgba(255,255,255,0.15); backdrop-filter: blur(10px);
            display: flex; align-items: center; justify-content: center;
            font-size: 36px; color: #fff; border: 1px solid rgba(255,255,255,0.2);
            margin-bottom: 8px;
        }

        .left-features {
            list-style: none; padding: 0; margin: 24px 0 0; text-align: left;
        }
        .left-features li {
            display: flex; align-items: center; gap: 10px;
            color: rgba(255,255,255,0.85); font-size: 14px; margin-bottom: 12px;
        }
        .left-features li i { color: #a5f3fc; font-size: 16px; }

        .auth-right { padding: 56px 48px; }

        .back-link {
            display: inline-flex; align-items: center; gap: 5px;
            color: var(--text-3); font-size: 13px; text-decoration: none;
            margin-bottom: 32px; transition: color 0.15s;
        }
        .back-link:hover { color: var(--accent); text-decoration: none; }

        .auth-right h2 { font-size: 32px; margin-bottom: 6px; }
        .auth-right .sub { color: var(--text-2); margin-bottom: 32px; font-size: 14px; }

        .form-group { margin-bottom: 16px; }
        .form-group label {
            display: block; font-size: 11px; font-weight: 700;
            text-transform: uppercase; letter-spacing: 0.6px;
            color: var(--text-2); margin-bottom: 6px;
        }
        .input-wrap { position: relative; }
        .input-wrap i {
            position: absolute; left: 12px; top: 50%; transform: translateY(-50%);
            color: var(--text-3); font-size: 15px; pointer-events: none;
        }
        .input-wrap .form-control { padding-left: 38px; }
        .form-control { width: 100%; }

        .forgot-link {
            display: block; text-align: right; font-size: 12.5px;
            color: var(--accent); margin-top: 6px; text-decoration: none;
        }
        .forgot-link:hover { text-decoration: underline; }

        .btn-login {
            width: 100%; padding: 13px; font-size: 15px; font-weight: 700;
            background: var(--accent); color: #fff; border: none;
            border-radius: 10px; cursor: pointer; margin-top: 8px;
            transition: all 0.18s; display: flex; align-items: center;
            justify-content: center; gap: 8px;
        }
        .btn-login:hover { background: var(--accent-text); transform: translateY(-1px); box-shadow: 0 6px 20px rgba(79,70,229,0.3); }

        .divider { display: flex; align-items: center; gap: 12px; margin: 22px 0; }
        .divider::before, .divider::after {
            content:''; flex:1; height:1px; background: var(--border);
        }
        .divider span { font-size: 12px; color: var(--text-3); white-space: nowrap; }

        .auth-link { margin-top: 24px; font-size: 14px; color: var(--text-2); text-align: center; }
        .auth-link a { color: var(--accent); font-weight: 600; }
    </style>
</head>
<body>
<div class="auth-body">
    <div class="auth-left">
        <div class="auth-left-inner">
            <div class="left-brand-icon"><i class="bi bi-images"></i></div>
            <div>
                <div class="auth-brand">DynamicPic</div>
                <div class="auth-brand-sub">Media Hub</div>
            </div>
            <p class="auth-tagline">Your personal media vault — upload, organise, explore, and map every moment.</p>
            <ul class="left-features">
                <li><i class="bi bi-check-circle-fill"></i> Smart album management</li>
                <li><i class="bi bi-check-circle-fill"></i> Explore the world's photography</li>
                <li><i class="bi bi-check-circle-fill"></i> Interactive photo map</li>
                <li><i class="bi bi-check-circle-fill"></i> Secure, encrypted storage</li>
            </ul>
        </div>
    </div>

    <div class="auth-right">
        <a href="${pageContext.request.contextPath}/" class="back-link">
            <i class="bi bi-arrow-left"></i> Back to home
        </a>

        <h2>Welcome back</h2>
        <p class="sub">Sign in to your DynamicPic account to continue.</p>

        <% if (loginSuccess != null) { %>
            <div class="alert alert-success"><i class="bi bi-check-circle-fill"></i> <%= loginSuccess %></div>
        <% } %>
        <% if (loginError != null) { %>
            <div class="alert alert-danger"><i class="bi bi-exclamation-triangle-fill"></i> <%= loginError %></div>
        <% } %>

        <form action="${pageContext.request.contextPath}/login" method="post">
            <div class="form-group">
                <label>Email Address</label>
                <div class="input-wrap">
                    <i class="bi bi-envelope"></i>
                    <input type="email" name="email" class="form-control" placeholder="you@example.com" required autocomplete="email">
                </div>
            </div>
            <div class="form-group">
                <label>Password</label>
                <div class="input-wrap">
                    <i class="bi bi-lock"></i>
                    <input type="password" name="password" class="form-control" placeholder="••••••••" required autocomplete="current-password">
                </div>
                <a href="${pageContext.request.contextPath}/forgot-password" class="forgot-link">Forgot password?</a>
            </div>
            <button type="submit" class="btn-login">
                <i class="bi bi-box-arrow-in-right"></i> Sign In
            </button>
        </form>

        <div class="divider"><span>New here?</span></div>

        <div class="auth-link">
            Don't have an account? <a href="${pageContext.request.contextPath}/signup">Create one free</a>
        </div>
    </div>
</div>
</body>
</html>
