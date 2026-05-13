<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>DynamicPic — Your Media Hub</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/main.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { overflow:auto; display:block; }
        .site { display:flex; flex-direction:column; min-height:100vh; }

        /* ── Nav ────────────────────────────────── */
        .site-nav {
            display:flex; justify-content:space-between; align-items:center;
            padding:18px 64px; background:var(--surface);
            border-bottom:1px solid var(--border); position:sticky; top:0; z-index:50;
        }
        .site-nav .brand { font-family:var(--serif); font-size:22px; color:var(--accent); font-weight:400; }
        .site-nav .nav-links-top { display:flex; gap:24px; align-items:center; }
        .site-nav .nav-links-top a { color:var(--text-2); font-size:14px; font-weight:500; text-decoration:none; transition:color 0.15s; }
        .site-nav .nav-links-top a:hover { color:var(--accent); }
        .nav-btns { display:flex; gap:10px; }

        /* ── Hero ────────────────────────────────── */
        .hero {
            flex:1; display:flex; align-items:center; justify-content:center;
            padding:100px 64px; text-align:center; flex-direction:column;
            background: linear-gradient(160deg, #eef2ff 0%, #f5f3ff 40%, #faf5ff 100%);
            position:relative; overflow:hidden;
        }
        .hero-bg-circles {
            position:absolute; inset:0; overflow:hidden; pointer-events:none;
        }
        .hero-bg-circles::before {
            content:''; position:absolute; top:-120px; right:-100px;
            width:600px; height:600px; border-radius:50%;
            background:radial-gradient(circle, rgba(79,70,229,0.08) 0%, transparent 70%);
        }
        .hero-bg-circles::after {
            content:''; position:absolute; bottom:-80px; left:-80px;
            width:400px; height:400px; border-radius:50%;
            background:radial-gradient(circle, rgba(99,102,241,0.06) 0%, transparent 70%);
        }
        .hero-eyebrow {
            display:inline-flex; align-items:center; gap:6px;
            padding:6px 14px; background:var(--accent-light);
            border:1px solid #c7d2fe; border-radius:20px;
            font-size:12px; font-weight:700; color:var(--accent-text);
            letter-spacing:0.5px; margin-bottom:22px; position:relative; z-index:1;
        }
        .hero h1 {
            font-family:var(--serif); font-size:68px; line-height:1.08;
            color:var(--text-1); margin-bottom:20px; position:relative; z-index:1;
        }
        .hero h1 span { color:var(--accent); }
        .hero-sub {
            font-size:18px; color:var(--text-2); max-width:560px; line-height:1.7;
            margin-bottom:40px; position:relative; z-index:1;
        }
        .hero-actions { display:flex; gap:14px; position:relative; z-index:1; }
        .hero-actions .btn { padding:14px 30px; font-size:15px; border-radius:10px; }

        /* ── Stats strip ────────────────────────── */
        .stats-strip {
            display:flex; justify-content:center; gap:48px;
            padding:32px 64px; background:var(--surface);
            border-top:1px solid var(--border); border-bottom:1px solid var(--border);
        }
        .stat-item { text-align:center; }
        .stat-item .num { font-family:var(--serif); font-size:36px; color:var(--accent); }
        .stat-item .lbl { font-size:13px; color:var(--text-3); font-weight:500; margin-top:2px; }

        /* ── Features ────────────────────────────── */
        .features { padding:80px 64px; background:var(--bg); }
        .features-inner { max-width:1100px; margin:0 auto; }
        .features h2 { font-family:var(--serif); font-size:40px; text-align:center; margin-bottom:10px; }
        .features .feat-sub { text-align:center; color:var(--text-2); margin-bottom:52px; font-size:15px; }
        .feat-grid {
            display:grid; grid-template-columns:repeat(3,1fr); gap:24px;
        }
        .feat-card {
            padding:28px; border-radius:14px; border:1px solid var(--border);
            background:var(--surface); transition:all 0.2s; position:relative; overflow:hidden;
        }
        .feat-card::before {
            content:''; position:absolute; top:0; left:0; right:0; height:3px;
            background:linear-gradient(90deg, var(--accent), #818cf8);
            transform:scaleX(0); transform-origin:left; transition:transform 0.25s;
        }
        .feat-card:hover { box-shadow:var(--shadow); transform:translateY(-3px); }
        .feat-card:hover::before { transform:scaleX(1); }
        .feat-icon {
            width:48px; height:48px; border-radius:12px; background:var(--accent-light);
            display:flex; align-items:center; justify-content:center;
            font-size:22px; color:var(--accent); margin-bottom:16px;
        }
        .feat-card h3 { font-size:17px; font-weight:700; margin-bottom:8px; }
        .feat-card p  { font-size:13.5px; color:var(--text-2); line-height:1.65; }

        /* ── CTA ────────────────────────────────── */
        .cta-band {
            padding:80px 64px; text-align:center;
            background:linear-gradient(135deg, #4f46e5, #6366f1);
            color:#fff;
        }
        .cta-band h2 { font-family:var(--serif); font-size:42px; margin-bottom:14px; }
        .cta-band p  { font-size:16px; opacity:0.85; margin-bottom:32px; }
        .btn-white {
            padding:14px 32px; background:#fff; color:var(--accent);
            border:none; border-radius:10px; font-size:15px; font-weight:700;
            cursor:pointer; text-decoration:none; display:inline-flex; gap:8px; align-items:center;
            transition:all 0.18s;
        }
        .btn-white:hover { transform:translateY(-2px); box-shadow:0 8px 24px rgba(0,0,0,0.2); }

        /* ── Footer ─────────────────────────────── */
        .site-footer {
            padding:24px 64px; text-align:center; font-size:13px;
            color:var(--text-3); background:var(--surface); border-top:1px solid var(--border);
        }

        @media(max-width:900px) {
            .hero h1 { font-size:44px; }
            .feat-grid { grid-template-columns:1fr; }
            .stats-strip { gap:28px; flex-wrap:wrap; padding:24px; }
            .site-nav, .features, .cta-band { padding-left:24px; padding-right:24px; }
        }
    </style>
</head>
<body>
<div class="site">
    <!-- Nav -->
    <nav class="site-nav">
        <div class="brand">DynamicPic</div>
        <div class="nav-btns">
            <a href="${pageContext.request.contextPath}/login"  class="btn btn-secondary btn-sm">Sign In</a>
            <a href="${pageContext.request.contextPath}/signup" class="btn btn-primary btn-sm"><i class="bi bi-rocket-takeoff"></i> Get Started</a>
        </div>
    </nav>

    <!-- Hero -->
    <section class="hero">
        <div class="hero-bg-circles"></div>
        <div class="hero-eyebrow"><i class="bi bi-stars"></i> Your Personal Media Hub</div>
        <h1>Organise every<br><span>memory.</span></h1>
        <p class="hero-sub">Upload photos and videos, build beautiful albums, explore curated photography from around the world, and pin every memory on an interactive map.</p>
        <div class="hero-actions">
            <a href="${pageContext.request.contextPath}/signup" class="btn btn-primary">
                <i class="bi bi-rocket-takeoff"></i> Start Free — No Card Needed
            </a>
            <a href="${pageContext.request.contextPath}/login" class="btn btn-secondary">
                <i class="bi bi-arrow-right-circle"></i> Sign In
            </a>
        </div>
    </section>

    <!-- Stats -->
    <div class="stats-strip">
        <div class="stat-item"><div class="num">500MB</div><div class="lbl">Max file size</div></div>
        <div class="stat-item"><div class="num">7</div><div class="lbl">Accepted formats</div></div>
        <div class="stat-item"><div class="num">∞</div><div class="lbl">Albums per user</div></div>
        <div class="stat-item"><div class="num">SHA-256</div><div class="lbl">Password encryption</div></div>
    </div>

    <!-- Features -->
    <section class="features">
        <div class="features-inner">
            <h2>Everything in one place</h2>
            <p class="feat-sub">A complete media management platform built for photographers, creators, and memory-keepers.</p>
            <div class="feat-grid">
                <div class="feat-card">
                    <div class="feat-icon"><i class="bi bi-cloud-upload"></i></div>
                    <h3>Fast Upload</h3>
                    <p>Drag &amp; drop photos, videos, and PDFs. Files are validated server-side and catalogued automatically.</p>
                </div>
                <div class="feat-card">
                    <div class="feat-icon"><i class="bi bi-folder2-open"></i></div>
                    <h3>Smart Albums</h3>
                    <p>Create albums with custom cover images and descriptions. View photos in a beautiful masonry grid.</p>
                </div>
                <div class="feat-card">
                    <div class="feat-icon"><i class="bi bi-compass"></i></div>
                    <h3>Explore Feed</h3>
                    <p>Browse curated global photography. Search by keyword and save images directly to your gallery.</p>
                </div>
                <div class="feat-card">
                    <div class="feat-icon"><i class="bi bi-geo-alt"></i></div>
                    <h3>Photo Map</h3>
                    <p>Drop pins on an interactive world map. Geocode locations automatically and revisit every journey.</p>
                </div>
                <div class="feat-card">
                    <div class="feat-icon"><i class="bi bi-shield-lock"></i></div>
                    <h3>Secure by Default</h3>
                    <p>Passwords hashed with SHA-256 + salt. Sessions invalidated on logout. Full audit trail for admins.</p>
                </div>
                <div class="feat-card">
                    <div class="feat-icon"><i class="bi bi-person-gear"></i></div>
                    <h3>Admin Controls</h3>
                    <p>Full user management, role assignment, and an audit log dashboard for account administrators.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA -->
    <section class="cta-band">
        <h2>Ready to dive in?</h2>
        <p>Create your free account and start organising your media today.</p>
        <a href="${pageContext.request.contextPath}/signup" class="btn-white">
            <i class="bi bi-arrow-right-circle-fill"></i> Create Free Account
        </a>
    </section>

    <footer class="site-footer">
        &copy; 2025 DynamicPic. All rights reserved. &nbsp;·&nbsp;
        <a href="${pageContext.request.contextPath}/login" style="color:var(--accent);">Sign In</a>
    </footer>
</div>
</body>
</html>
