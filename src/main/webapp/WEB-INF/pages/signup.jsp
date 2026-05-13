<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    response.setHeader("Cache-Control","no-cache,no-store,must-revalidate");
    response.setHeader("Pragma","no-cache");
    response.setDateHeader("Expires",0);
    String signupError = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account — DynamicPic</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/main.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { overflow: auto; display: block; }
        .auth-body { min-height: 100vh; }
        .auth-left { background: linear-gradient(145deg, #1e1b4b 0%, #3730a3 50%, #4f46e5 100%); }
        .auth-left-inner {
            position: relative; z-index: 1;
            display: flex; flex-direction: column; align-items: center;
            justify-content: center; height: 100%; gap: 18px; text-align: center; padding: 48px;
        }
        .left-brand-icon {
            width: 80px; height: 80px; border-radius: 22px;
            background: rgba(255,255,255,0.15); display: flex; align-items: center;
            justify-content: center; font-size: 36px; color: #fff;
            border: 1px solid rgba(255,255,255,0.2); margin-bottom: 8px;
        }
        .steps { margin-top: 24px; text-align: left; }
        .step {
            display: flex; align-items: flex-start; gap: 14px;
            margin-bottom: 20px;
        }
        .step-num {
            width: 28px; height: 28px; border-radius: 50%;
            background: rgba(255,255,255,0.2); color: #fff;
            display: flex; align-items: center; justify-content: center;
            font-size: 12px; font-weight: 800; flex-shrink: 0; margin-top: 2px;
        }
        .step-text h4 { color: #fff; font-size: 14px; font-weight: 700; margin-bottom: 2px; }
        .step-text p  { color: rgba(255,255,255,0.7); font-size: 12.5px; }

        .auth-right { padding: 48px; overflow-y: auto; }
        .back-link {
            display: inline-flex; align-items: center; gap: 5px;
            color: var(--text-3); font-size: 13px; text-decoration: none;
            margin-bottom: 28px; transition: color 0.15s;
        }
        .back-link:hover { color: var(--accent); text-decoration: none; }

        .auth-right h2 { font-size: 30px; margin-bottom: 6px; }
        .auth-right .sub { color: var(--text-2); margin-bottom: 28px; font-size: 14px; }

        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .form-group { margin-bottom: 14px; }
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

        .password-strength {
            height: 4px; border-radius: 2px; margin-top: 6px;
            background: var(--border); overflow: hidden;
        }
        .ps-bar {
            height: 100%; width: 0%; border-radius: 2px;
            transition: width 0.3s, background 0.3s;
        }

        .terms {
            font-size: 12px; color: var(--text-3); margin: 12px 0;
        }
        .terms a { color: var(--accent); }

        .btn-signup {
            width: 100%; padding: 13px; font-size: 15px; font-weight: 700;
            background: var(--accent); color: #fff; border: none;
            border-radius: 10px; cursor: pointer; margin-top: 4px;
            transition: all 0.18s; display: flex; align-items: center;
            justify-content: center; gap: 8px;
        }
        .btn-signup:hover { background: var(--accent-text); transform: translateY(-1px); box-shadow: 0 6px 20px rgba(79,70,229,0.3); }

        .auth-link { margin-top: 20px; font-size: 14px; color: var(--text-2); text-align: center; }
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
            <p class="auth-tagline">Join thousands who trust DynamicPic to preserve their memories.</p>
            <div class="steps">
                <div class="step">
                    <div class="step-num">1</div>
                    <div class="step-text">
                        <h4>Create your account</h4>
                        <p>Takes under 60 seconds, no credit card needed.</p>
                    </div>
                </div>
                <div class="step">
                    <div class="step-num">2</div>
                    <div class="step-text">
                        <h4>Upload your media</h4>
                        <p>Photos, videos, PDFs — up to 500 MB per file.</p>
                    </div>
                </div>
                <div class="step">
                    <div class="step-num">3</div>
                    <div class="step-text">
                        <h4>Organise &amp; explore</h4>
                        <p>Albums, maps, and a global explore feed.</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="auth-right">
        <a href="${pageContext.request.contextPath}/login" class="back-link">
            <i class="bi bi-arrow-left"></i> Already have an account?
        </a>

        <h2>Get started free</h2>
        <p class="sub">Create your DynamicPic account in seconds.</p>

        <% if (signupError != null) { %>
            <div class="alert alert-danger"><i class="bi bi-exclamation-triangle-fill"></i> <%= signupError %></div>
        <% } %>

        <form action="${pageContext.request.contextPath}/signup" method="post">
            <div class="form-row">
                <div class="form-group">
                    <label>First Name</label>
                    <div class="input-wrap">
                        <i class="bi bi-person"></i>
                        <input type="text" name="firstName" class="form-control" placeholder="Jane" required>
                    </div>
                </div>
                <div class="form-group">
                    <label>Last Name</label>
                    <div class="input-wrap">
                        <i class="bi bi-person"></i>
                        <input type="text" name="lastName" class="form-control" placeholder="Smith" required>
                    </div>
                </div>
            </div>

            <div class="form-group">
                <label>Email Address</label>
                <div class="input-wrap">
                    <i class="bi bi-envelope"></i>
                    <input type="email" name="email" class="form-control" placeholder="jane@example.com" required autocomplete="email">
                </div>
            </div>

            <div class="form-group">
                <label>Password <span style="color:var(--text-3);font-weight:400;text-transform:none;letter-spacing:0;">(min. 6 chars)</span></label>
                <div class="input-wrap">
                    <i class="bi bi-lock"></i>
                    <input type="password" name="password" id="pwField" class="form-control" placeholder="••••••••" required minlength="6" oninput="checkStrength(this.value)">
                </div>
                <div class="password-strength"><div class="ps-bar" id="psBar"></div></div>
            </div>

            <p class="terms">By creating an account you agree to our <a href="#">Terms of Service</a> and <a href="#">Privacy Policy</a>.</p>

            <button type="submit" class="btn-signup">
                <i class="bi bi-rocket-takeoff"></i> Create Account
            </button>
        </form>

        <div class="auth-link">
            Already have an account? <a href="${pageContext.request.contextPath}/login">Sign in</a>
        </div>
    </div>
</div>

<script>
function checkStrength(val) {
    var bar = document.getElementById('psBar');
    var len = val.length;
    var pct = 0, color = '#ef4444';
    if (len >= 6)  { pct = 33; color = '#f59e0b'; }
    if (len >= 10) { pct = 66; color = '#3b82f6'; }
    if (len >= 14 && /[A-Z]/.test(val) && /[0-9]/.test(val)) { pct = 100; color = '#10b981'; }
    bar.style.width = pct + '%';
    bar.style.background = color;
}
</script>
</body>
</html>
