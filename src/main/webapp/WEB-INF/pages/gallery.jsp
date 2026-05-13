<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.DynamicPic.model.User, com.DynamicPic.model.Photo" %>
<%
    User galleryUser = (User) session.getAttribute("user");
    if (galleryUser == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    List<Photo> photos = (List<Photo>) request.getAttribute("photos");
    boolean hasPhotos  = photos != null && !photos.isEmpty();
    response.setHeader("Cache-Control","no-cache,no-store,must-revalidate");
    response.setHeader("Pragma","no-cache"); response.setDateHeader("Expires",0);
    request.setAttribute("pageTitle", "Gallery");
    request.setAttribute("pageSub",   "Your Archive");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gallery — DynamicPic</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/main.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        .gallery-layout {
            display: grid;
            grid-template-columns: 1fr 320px;
            gap: 24px;
            align-items: start;
        }
        /* Masonry */
        .masonry-scroll {
            overflow-y: auto; max-height: calc(100vh - 140px); padding-right: 6px;
        }
        .masonry-scroll::-webkit-scrollbar { width: 4px; }
        .masonry-scroll::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }
        .masonry { columns: 2; column-gap: 14px; }

        .m-item {
            break-inside: avoid; margin-bottom: 14px; border-radius: 10px;
            overflow: hidden; cursor: pointer; position: relative;
            border: 2px solid transparent; box-shadow: var(--shadow-sm);
            transition: all 0.22s;
        }
        .m-item:hover { transform: translateY(-3px); box-shadow: var(--shadow); border-color: var(--accent-2); }
        .m-item.selected { border-color: var(--accent); box-shadow: 0 0 0 3px rgba(79,70,229,0.2), var(--shadow); }
        .m-item img { width: 100%; display: block; }
        .m-overlay {
            position: absolute; inset: 0;
            background: linear-gradient(to top, rgba(15,23,42,0.6) 0%, transparent 55%);
            opacity: 0; transition: opacity 0.2s;
            display: flex; align-items: flex-end; padding: 10px;
        }
        .m-item:hover .m-overlay { opacity: 1; }
        .m-overlay-title {
            color: #fff; font-size: 11.5px; font-weight: 600;
            white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 100%;
        }

        /* Detail panel */
        .detail-panel {
            background: var(--surface); border: 1px solid var(--border);
            border-radius: 14px; padding: 22px; position: sticky; top: 20px;
            box-shadow: var(--shadow-sm);
        }
        .detail-panel .panel-label {
            font-size: 10px; font-weight: 800; text-transform: uppercase;
            letter-spacing: 1.5px; color: var(--text-3); margin-bottom: 16px;
        }
        .no-select {
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            min-height: 180px; color: var(--text-3); text-align: center;
        }
        .no-select i { font-size: 36px; margin-bottom: 10px; opacity: 0.5; }
        .no-select p  { font-size: 13px; }
        .detail-img {
            width: 100%; border-radius: 10px; object-fit: cover;
            max-height: 200px; margin-bottom: 14px; box-shadow: var(--shadow-sm);
        }
        .detail-title { font-size: 18px; font-weight: 700; margin-bottom: 4px; }
        .detail-location {
            display: flex; align-items: center; gap: 4px;
            font-size: 12px; color: var(--text-2); margin-bottom: 14px;
        }
        .spec-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin: 14px 0; }
        .spec-cell {
            background: var(--surface-2); border-radius: 8px; padding: 10px 12px;
            border: 1px solid var(--border);
        }
        .spec-cell .sc-label { font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.7px; color: var(--accent); }
        .spec-cell .sc-val   { font-size: 14px; font-weight: 600; color: var(--text-1); margin-top: 3px; }
        .detail-actions { display: flex; gap: 8px; margin-top: 14px; }
        .action-btn {
            flex: 1; padding: 9px; border-radius: 8px; border: 1px solid var(--border);
            background: var(--surface-2); color: var(--text-2); cursor: pointer;
            font-size: 12px; font-weight: 600; text-align: center; text-decoration: none;
            display: flex; align-items: center; justify-content: center; gap: 5px;
            transition: all 0.18s;
        }
        .action-btn:hover { border-color: var(--accent); color: var(--accent); background: var(--accent-light); }

        /* Empty state */
        .empty-gallery {
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            min-height: 340px; border: 2px dashed var(--border); border-radius: 14px;
            color: var(--text-3); text-align: center; padding: 48px;
        }
        .empty-gallery i { font-size: 48px; margin-bottom: 14px; opacity: 0.5; }
        .empty-gallery h3 { font-size: 22px; font-family: var(--serif); color: var(--text-2); margin-bottom: 8px; }

        @media(max-width:900px) {
            .gallery-layout { grid-template-columns: 1fr; }
            .detail-panel { position: static; }
        }
    </style>
</head>
<body>
<jsp:include page="../components/sidebar.jsp"/>
<div class="main-content">
    <jsp:include page="../components/topbar.jsp"/>
    <div class="page-body">

        <div class="page-heading">
            <div class="eyebrow">Recent Collections</div>
            <h1>Your Archive</h1>
        </div>

        <div class="gallery-layout">
            <!-- Masonry -->
            <div class="masonry-scroll">
                <% if (!hasPhotos) { %>
                    <div class="empty-gallery">
                        <i class="bi bi-images"></i>
                        <h3>No photos yet</h3>
                        <p>Upload files to start building your archive.</p>
                        <a href="${pageContext.request.contextPath}/upload" class="btn btn-primary btn-sm" style="margin-top:16px;">
                            <i class="bi bi-cloud-upload"></i> Upload Now
                        </a>
                    </div>
                <% } else { %>
                    <div class="masonry" id="masonryGrid">
                        <% for (Photo p : photos) {
                            String src   = request.getContextPath() + "/uploads/" + galleryUser.getUserId() + "/" + p.getFilePath();
                            String title = p.getTitle() != null && !p.getTitle().isEmpty() ? p.getTitle() : p.getFilePath();
                        %>
                            <div class="m-item"
                                 data-id="<%= p.getPhotoId() %>"
                                 data-title="<%= title %>"
                                 data-src="<%= src %>"
                                 data-aperture="<%= p.getAperture() != null ? p.getAperture() : "–" %>"
                                 data-shutter="<%= p.getShutterSpeed() != null ? p.getShutterSpeed() : "–" %>"
                                 data-iso="<%= p.getIso() != null ? p.getIso() : "–" %>"
                                 data-focal="<%= p.getFocalLength() != null ? p.getFocalLength() : "–" %>"
                                 data-location="<%= p.getLocationTag() != null ? p.getLocationTag() : "" %>"
                                 onclick="selectPhoto(this)">
                                <img src="<%= src %>" alt="<%= title %>" loading="lazy">
                                <div class="m-overlay">
                                    <span class="m-overlay-title"><%= title %></span>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <!-- Detail panel -->
            <div class="detail-panel">
                <div class="panel-label">Selected Photo</div>
                <div id="noSelect" class="no-select">
                    <i class="bi bi-hand-index-thumb"></i>
                    <p>Click any photo to see its details here.</p>
                </div>
                <div id="photoDetail" style="display:none;">
                    <img id="dImg" src="" alt="" class="detail-img">
                    <div class="detail-title" id="dTitle">—</div>
                    <div class="detail-location" id="dLocation" style="display:none;">
                        <i class="bi bi-geo-alt-fill" style="color:var(--accent);"></i>
                        <span id="dLocationText"></span>
                    </div>
                    <div class="spec-grid">
                        <div class="spec-cell">
                            <div class="sc-label">Aperture</div>
                            <div class="sc-val" id="dAperture">—</div>
                        </div>
                        <div class="spec-cell">
                            <div class="sc-label">Shutter</div>
                            <div class="sc-val" id="dShutter">—</div>
                        </div>
                        <div class="spec-cell">
                            <div class="sc-label">ISO</div>
                            <div class="sc-val" id="dIso">—</div>
                        </div>
                        <div class="spec-cell">
                            <div class="sc-label">Focal</div>
                            <div class="sc-val" id="dFocal">—</div>
                        </div>
                    </div>
                    <div class="detail-actions">
                        <a id="dDownload" href="#" download class="action-btn">
                            <i class="bi bi-download"></i> Download
                        </a>
                    </div>
                </div>
            </div>
        </div>

    </div>
</div>

<script>
let selected = null;
function selectPhoto(el) {
    if (selected) selected.classList.remove('selected');
    el.classList.add('selected');
    selected = el;
    const d = el.dataset;
    document.getElementById('noSelect').style.display = 'none';
    document.getElementById('photoDetail').style.display = 'block';
    document.getElementById('dImg').src      = d.src;
    document.getElementById('dTitle').textContent   = d.title;
    document.getElementById('dAperture').textContent = d.aperture;
    document.getElementById('dShutter').textContent  = d.shutter;
    document.getElementById('dIso').textContent      = d.iso;
    document.getElementById('dFocal').textContent    = d.focal;
    document.getElementById('dDownload').href        = d.src;
    const locEl = document.getElementById('dLocation');
    if (d.location && d.location.trim()) {
        document.getElementById('dLocationText').textContent = d.location;
        locEl.style.display = 'flex';
    } else { locEl.style.display = 'none'; }
}

// Local search override
window.handleSearch = function(val) {
    val = val.trim().toLowerCase();
    document.querySelectorAll('.m-item').forEach(function(item) {
        var t = (item.dataset.title || '').toLowerCase();
        item.style.display = (!val || t.includes(val)) ? '' : 'none';
    });
};
</script>
</body>
</html>
