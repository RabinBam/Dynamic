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
        body { overflow: auto; display: block; background: var(--bg); }
        .landing {
            min-height: 100vh;
            display: flex; flex-direction: column;
        }
        .landing-nav {
            display: flex; justify-content: space-between; align-items: center;
            padding: 20px 60px;
            background: var(--surface);
            border-bottom: 1px solid var(--border);
        }
        .landing-nav .brand { font-family: var(--serif); font-size: 22px; color: var(--accent); }
        .landing-nav .nav-btns { display: flex; gap: 10px; }
        .hero {
            flex: 1;
            display: flex; align-items: center; justify-content: center;
            padding: 80px 60px;
            background: linear-gradient(135deg, #eef2ff 0%, #f5f3ff 50%, #faf5ff 100%);
            text-align: center; flex-direction: column;
            position: relative; overflow: hidden;
        }
        .hero::before {
            content:'';
            position:absolute; inset:0;
            background: url("data:image/svg+xml,%3Csvg width='60' height='60' viewBox='0 0 60 60' xmlns='http://www.w3.org/2000/svg'%3E%3Cg fill='none' fill-rule='evenodd'%3E%3Cg fill='%234f46e5' fill-opacity='0.04'%3E%3Cpath d='M36 34v-4h-2v4h-4v2h4v4h2v-4h4v-2h-4zm0-30V0h-2v4h-4v2h4v4h2V6h4V4h-4zM6 34v-4H4v4H0v2h4v4h2v-4h4v-2H6zM6 4V0H4v4H0v2h4v4h2V6h4V4H6z'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E") repeat;
        }
        .hero-eyebrow { font-size: 12px; font-weight: 700; letter-spacing: 2px; text-transform: uppercase; color: var(--accent); margin-bottom: 16px; z-index:1; }
        .hero h1 { font-family: var(--serif); font-size: 64px; line-height: 1.1; color: var(--text-1); margin-bottom: 20px; z-index:1; }
        .hero h1 span { color: var(--accent); }
        .hero p { font-size: 18px; color: var(--text-2); max-width: 540px; line-height: 1.7; margin-bottom: 36px; z-index:1; }
        .hero-actions { display: flex; gap: 14px; z-index:1; }
        .hero-actions .btn { padding: 13px 28px; font-size: 15px; border-radius: 10px; }

        .features {
            padding: 80px 60px;
            background: var(--surface);
        }
        .features h2 { font-family: var(--serif); font-size: 36px; text-align: center; margin-bottom: 48px; }
        .feat-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 24px; max-width: 900px; margin: 0 auto; }
        .feat-card {
            padding: 28px; border-radius: 14px;
            border: 1px solid var(--border); background: var(--bg);
            text-align: center; transition: all 0.2s;
        }
        .feat-card:hover { border-color: var(--accent); transform: translateY(-3px); box-shadow: var(--shadow); }
        .feat-icon { font-size: 36px; color: var(--accent); margin-bottom: 14px; }
        .feat-card h3 { font-size: 17px; font-weight: 700; margin-bottom: 8px; }
        .feat-card p  { font-size: 13px; color: var(--text-2); line-height: 1.6; }

        .landing-footer {
            text-align: center; padding: 24px;
            border-top: 1px solid var(--border);
            font-size: 13px; color: var(--text-3);
            background: var(--surface);
        }

        @media(max-width:700px) {
            .landing-nav { padding: 16px 20px; }
            .hero { padding: 60px 24px; }
            .hero h1 { font-size: 42px; }
            .feat-grid { grid-template-columns: 1fr; }
            .features { padding: 60px 24px; }
        }
    </style>
</head>
<body>
<div class="landing">
    <nav class="landing-nav">
        <div class="brand">DynamicPic</div>
        <div class="nav-btns">
            <a href="${pageContext.request.contextPath}/login"  class="btn btn-secondary">Log In</a>
            <a href="${pageContext.request.contextPath}/signup" class="btn btn-primary">Get Started</a>
        </div>
    </nav>

    <section class="hero">
        <div class="hero-eyebrow">Your Personal Media Hub</div>
        <h1>Organise. Explore.<br><span>Remember.</span></h1>
        <p>Upload your photos, arrange them into albums, discover stunning images from around the world, and map every memory.</p>
        <div class="hero-actions">
            <a href="${pageContext.request.contextPath}/signup" class="btn btn-primary"><i class="bi bi-rocket-takeoff"></i> Start Free</a>
            <a href="${pageContext.request.contextPath}/login"  class="btn btn-secondary"><i class="bi bi-arrow-right-circle"></i> Sign In</a>
        </div>
    </section>

    <section class="features">
        <h2>Everything you need</h2>
        <div class="feat-grid">
            <div class="feat-card">
                <div class="feat-icon"><i class="bi bi-folder2-open"></i></div>
                <h3>Smart Albums</h3>
                <p>Create and manage photo albums with ease. Organise your memories exactly the way you want.</p>
            </div>
            <div class="feat-card">
                <div class="feat-icon"><i class="bi bi-compass"></i></div>
                <h3>Explore Feed</h3>
                <p>Browse curated photography from around the globe and save images directly to your gallery.</p>
            </div>
            <div class="feat-card">
                <div class="feat-icon"><i class="bi bi-geo-alt"></i></div>
                <h3>Photo Map</h3>
                <p>Pin your photos to a world map and revisit the exact places where memories were made.</p>
            </div>
        </div>
    </section>

    <footer class="landing-footer">
        &copy; 2025 DynamicPic. All rights reserved.
    </footer>
</div>
</body>
</html>
