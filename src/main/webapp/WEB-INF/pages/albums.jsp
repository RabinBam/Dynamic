<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.Map, com.DynamicPic.model.User, com.DynamicPic.model.Album, com.DynamicPic.model.Photo, com.DynamicPic.dao.PhotoDAO" %>
<%
    User albumsUser = (User) session.getAttribute("user");
    if (albumsUser == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    List<Album> albums       = (List<Album>) request.getAttribute("albums");
    Map<Integer,Integer> cnt = (Map<Integer,Integer>) request.getAttribute("photoCounts");
    boolean hasAlbums = albums != null && !albums.isEmpty();
    response.setHeader("Cache-Control","no-cache,no-store,must-revalidate");
    response.setHeader("Pragma","no-cache"); response.setDateHeader("Expires",0);
    request.setAttribute("pageTitle", "Albums");
    request.setAttribute("pageSub",   "Collections");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Albums — DynamicPic</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/main.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        .albums-header { display:flex; justify-content:space-between; align-items:flex-end; flex-wrap:wrap; gap:14px; margin-bottom:28px; }

        .album-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(280px,1fr)); gap:20px; }

        .album-card {
            background:var(--surface); border:1px solid var(--border);
            border-radius:14px; overflow:hidden; cursor:pointer;
            box-shadow:var(--shadow-sm); transition:all 0.22s; position:relative;
        }
        .album-card:hover { transform:translateY(-4px); box-shadow:var(--shadow); border-color:var(--accent-2); }

        .album-card::after {
            content:'Open'; position:absolute; top:10px; right:10px;
            background:rgba(79,70,229,0.88); color:#fff;
            font-size:10px; font-weight:700; letter-spacing:0.5px;
            padding:3px 9px; border-radius:20px; opacity:0; transition:opacity 0.2s;
        }
        .album-card:hover::after { opacity:1; }

        .album-thumb { width:100%; height:170px; object-fit:cover; display:block; }
        .album-thumb-ph {
            width:100%; height:170px; background:linear-gradient(135deg,#eef2ff,#e0e7ff);
            display:flex; align-items:center; justify-content:center;
            font-size:44px; color:#a5b4fc;
        }
        .album-info { padding:16px; }
        .album-count {
            font-size:10px; font-weight:800; text-transform:uppercase; letter-spacing:0.8px;
            color:var(--accent); margin-bottom:5px;
        }
        .album-name { font-size:17px; font-weight:700; color:var(--text-1); margin-bottom:4px; }
        .album-desc { font-size:12.5px; color:var(--text-2); line-height:1.5; margin-bottom:12px; }
        .album-btns { display:flex; gap:8px; }
        .album-btn {
            flex:1; padding:7px 10px; border-radius:8px; font-size:12px; font-weight:600;
            cursor:pointer; border:1px solid var(--border); background:var(--surface-2);
            color:var(--text-2); transition:all 0.18s; display:flex; align-items:center;
            justify-content:center; gap:4px; text-decoration:none;
        }
        .album-btn:hover { border-color:var(--accent); color:var(--accent); background:var(--accent-light); }
        .album-btn.danger:hover { border-color:var(--danger); color:var(--danger); background:var(--danger-bg); }

        /* Create modal */
        .modal-bg { position:fixed; inset:0; background:rgba(15,23,42,0.45); backdrop-filter:blur(4px); display:none; justify-content:center; align-items:center; z-index:1000; }
        .modal-bg.open { display:flex; }
        .modal-box { background:var(--surface); border:1px solid var(--border); border-radius:16px; padding:32px; width:90%; max-width:460px; box-shadow:var(--shadow-lg); animation:fadeUp 0.2s ease; }
        @keyframes fadeUp { from{opacity:0;transform:translateY(14px)} to{opacity:1;transform:none} }
        .modal-title { font-family:var(--serif); font-size:26px; margin-bottom:6px; }
        .modal-sub   { color:var(--text-2); font-size:13px; margin-bottom:22px; }
        .mfield { display:flex; flex-direction:column; margin-bottom:13px; }
        .mfield label { font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; color:var(--text-2); margin-bottom:5px; }
        .mfield input, .mfield textarea { padding:10px 13px; border-radius:9px; border:1.5px solid var(--border); background:var(--surface-2); font-size:13.5px; color:var(--text-1); font-family:var(--font); transition:border-color 0.2s; }
        .mfield textarea { resize:vertical; min-height:72px; }
        .mfield input:focus, .mfield textarea:focus { outline:none; border-color:var(--accent); box-shadow:0 0 0 3px rgba(79,70,229,0.1); }
        .modal-actions { display:flex; gap:10px; justify-content:flex-end; margin-top:20px; }

        /* Viewer overlay */
        .viewer-overlay { position:fixed; inset:0; background:rgba(15,23,42,0.55); backdrop-filter:blur(6px); display:none; flex-direction:column; z-index:2000; }
        .viewer-overlay.open { display:flex; }
        .viewer-header {
            padding:18px 28px; display:flex; align-items:center; justify-content:space-between;
            background:var(--surface); border-bottom:1px solid var(--border);
        }
        .viewer-header h2 { font-family:var(--serif); font-size:26px; color:var(--text-1); margin:0; }
        .viewer-close {
            width:38px; height:38px; border-radius:50%; background:var(--surface-2);
            border:1px solid var(--border); cursor:pointer; font-size:16px;
            display:flex; align-items:center; justify-content:center; transition:all 0.18s;
        }
        .viewer-close:hover { background:var(--danger-bg); color:var(--danger); }
        .viewer-body { flex:1; overflow-y:auto; padding:24px; }
        .viewer-grid { columns:3; column-gap:14px; }
        @media(max-width:800px){ .viewer-grid { columns:2; } }
        .viewer-item {
            break-inside:avoid; margin-bottom:14px; border-radius:10px; overflow:hidden;
            cursor:pointer; position:relative; box-shadow:var(--shadow-sm); transition:all 0.2s;
        }
        .viewer-item:hover { transform:translateY(-3px); box-shadow:var(--shadow); }
        .viewer-item img { width:100%; display:block; }
        .viewer-item-lbl {
            position:absolute; bottom:0; left:0; right:0; padding:8px 10px;
            background:linear-gradient(to top, rgba(15,23,42,0.65) 0%, transparent);
            color:#fff; font-size:11px; font-weight:600;
            opacity:0; transition:opacity 0.2s;
        }
        .viewer-item:hover .viewer-item-lbl { opacity:1; }
        .viewer-empty { text-align:center; padding:60px 20px; color:var(--text-3); }

        /* Lightbox */
        .lightbox { position:fixed; inset:0; background:rgba(0,0,0,0.92); z-index:3000; display:none; justify-content:center; align-items:center; padding:20px; }
        .lightbox.open { display:flex; }
        .lightbox img { max-width:90vw; max-height:90vh; border-radius:10px; }
        .lightbox-close { position:absolute; top:18px; right:22px; width:36px; height:36px; border-radius:50%; background:#fff; border:none; cursor:pointer; font-size:16px; display:flex; align-items:center; justify-content:center; transition:all 0.2s; }
        .lightbox-close:hover { background:var(--danger); color:#fff; }
    </style>
</head>
<body>
<jsp:include page="../components/sidebar.jsp"/>
<div class="main-content">
    <jsp:include page="../components/topbar.jsp"/>
    <div class="page-body">

        <div class="albums-header">
            <div class="page-heading" style="margin-bottom:0;">
                <div class="eyebrow">Curation Hub</div>
                <h1>Your Albums</h1>
            </div>
            <button class="btn btn-primary" onclick="openCreate()">
                <i class="bi bi-plus-circle"></i> New Album
            </button>
        </div>

        <div class="album-grid" id="albumGrid">
            <% if (!hasAlbums) { %>
                <div class="empty-state" style="grid-column:1/-1;">
                    <i class="bi bi-folder2-open"></i>
                    <h3>No albums yet</h3>
                    <p>Create your first collection to organise your archive.</p>
                    <button class="btn btn-primary btn-sm" onclick="openCreate()" style="margin-top:16px;">
                        <i class="bi bi-plus-circle"></i> Create Album
                    </button>
                </div>
            <% } else {
                for (Album a : albums) {
                    int pCount = cnt != null && cnt.containsKey(a.getAlbumId()) ? cnt.get(a.getAlbumId()) : 0;
                    PhotoDAO pDao = new PhotoDAO();
                    List<Photo> aPhotos = pDao.findPhotosByAlbumId(a.getAlbumId());
                    StringBuilder photosJson = new StringBuilder("[");
                    for (int pi = 0; pi < aPhotos.size(); pi++) {
                        Photo ph = aPhotos.get(pi);
                        String t = ph.getTitle() != null && !ph.getTitle().isEmpty() ? ph.getTitle() : ph.getFilePath();
                        String s = request.getContextPath() + "/uploads/" + albumsUser.getUserId() + "/" + ph.getFilePath();
                        if (pi > 0) photosJson.append(",");
                        photosJson.append("{\"src\":\"").append(s).append("\",\"title\":\"").append(t.replace("\"","\\\"")).append("\"}");
                    }
                    photosJson.append("]");
            %>
                <div class="album-card"
                     data-album-id="<%= a.getAlbumId() %>"
                     data-album-name="<%= a.getAlbumName().replace("\"","&quot;") %>"
                     data-photos='<%= photosJson %>'
                     onclick="openViewer(this)">
                    <% if (a.getCoverImageUrl() != null && !a.getCoverImageUrl().isBlank()) { %>
                        <img class="album-thumb" src="<%= a.getCoverImageUrl() %>" alt="<%= a.getAlbumName() %>">
                    <% } else { %>
                        <div class="album-thumb-ph"><i class="bi bi-folder2"></i></div>
                    <% } %>
                    <div class="album-info">
                        <div class="album-count"><%= pCount %> Photo<%= pCount != 1 ? "s" : "" %></div>
                        <div class="album-name"><%= a.getAlbumName() %></div>
                        <% if (a.getDescription() != null && !a.getDescription().isBlank()) { %>
                            <div class="album-desc"><%= a.getDescription() %></div>
                        <% } %>
                        <div class="album-btns" onclick="event.stopPropagation()">
                            <button class="album-btn" onclick="openViewer(this.closest('.album-card'))">
                                <i class="bi bi-images"></i> View
                            </button>
                            <form action="${pageContext.request.contextPath}/albums" method="post" style="flex:1;" onsubmit="return confirm('Delete this album?');">
                                <input type="hidden" name="action"  value="delete">
                                <input type="hidden" name="albumId" value="<%= a.getAlbumId() %>">
                                <button type="submit" class="album-btn danger" style="width:100%;">
                                    <i class="bi bi-trash3"></i> Delete
                                </button>
                            </form>
                        </div>
                    </div>
                </div>
            <%  }
            } %>
        </div>

    </div>
</div>

<!-- Create modal -->
<div class="modal-bg" id="createModal">
    <div class="modal-box">
        <div class="modal-title">New Album</div>
        <p class="modal-sub">Give your collection a name and optional details.</p>
        <form action="${pageContext.request.contextPath}/albums" method="post">
            <input type="hidden" name="action" value="create">
            <div class="mfield"><label>Album Name *</label><input type="text" name="albumName" required maxlength="255" placeholder="e.g. Summer 2025"></div>
            <div class="mfield"><label>Description</label><textarea name="description" maxlength="500" placeholder="A short description…"></textarea></div>
            <div class="mfield"><label>Cover Image URL</label><input type="url" name="coverImageUrl" placeholder="https://…"></div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="closeCreate()">Cancel</button>
                <button type="submit" class="btn btn-primary"><i class="bi bi-folder-plus"></i> Create</button>
            </div>
        </form>
    </div>
</div>

<!-- Album viewer -->
<div class="viewer-overlay" id="albumViewer">
    <div class="viewer-header">
        <div>
            <h2 id="viewerName">Album</h2>
            <div id="viewerCount" style="font-size:13px;color:var(--text-2);margin-top:2px;"></div>
        </div>
        <button class="viewer-close" onclick="closeViewer()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="viewer-body">
        <div class="viewer-grid" id="viewerGrid"></div>
    </div>
</div>

<!-- Lightbox -->
<div class="lightbox" id="lightbox" onclick="closeLightbox(event)">
    <button class="lightbox-close" onclick="closeLightbox()"><i class="bi bi-x"></i></button>
    <img id="lightboxImg" src="" alt="">
</div>

<script>
function openCreate()  { document.getElementById('createModal').classList.add('open'); }
function closeCreate() { document.getElementById('createModal').classList.remove('open'); }
document.getElementById('createModal').addEventListener('click',function(e){ if(e.target===this) closeCreate(); });

function openViewer(card) {
    var name   = card.getAttribute('data-album-name');
    var photos = JSON.parse(card.getAttribute('data-photos') || '[]');
    document.getElementById('viewerName').textContent  = name;
    document.getElementById('viewerCount').textContent = photos.length + ' photo' + (photos.length !== 1 ? 's' : '');
    var grid = document.getElementById('viewerGrid');
    if (!photos.length) {
        grid.innerHTML = '<div class="viewer-empty"><i class="bi bi-images" style="font-size:40px;display:block;margin-bottom:12px;"></i><p>No photos in this album yet.</p></div>';
    } else {
        grid.innerHTML = photos.map(function(p) {
            return '<div class="viewer-item" onclick="openLightbox(\''+p.src+'\')"><img src="'+p.src+'" alt="'+p.title+'" loading="lazy" onerror="this.closest(\'.viewer-item\').style.display=\'none\'"><div class="viewer-item-lbl">'+p.title+'</div></div>';
        }).join('');
    }
    document.getElementById('albumViewer').classList.add('open');
    document.body.style.overflow = 'hidden';
}
function closeViewer() {
    document.getElementById('albumViewer').classList.remove('open');
    document.body.style.overflow = '';
}
function openLightbox(src) {
    document.getElementById('lightboxImg').src = src;
    document.getElementById('lightbox').classList.add('open');
}
function closeLightbox(e) {
    if (e && e.target !== document.getElementById('lightbox') && !e.target.closest('.lightbox-close')) return;
    document.getElementById('lightbox').classList.remove('open');
}
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') { closeLightbox(); closeViewer(); closeCreate(); }
});
window.handleSearch = function(val) {
    val = val.trim().toLowerCase();
    document.querySelectorAll('.album-card').forEach(function(c) {
        var n = (c.getAttribute('data-album-name') || '').toLowerCase();
        c.style.display = (!val || n.includes(val)) ? '' : 'none';
    });
};
</script>
</body>
</html>
