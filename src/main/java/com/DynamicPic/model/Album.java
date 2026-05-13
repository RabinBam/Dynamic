package com.DynamicPic.model;

public class Album {
    private int    albumId;
    private int    userId;
    private String albumName;
    private String description;
    private String coverImageUrl;

    public int    getAlbumId()                      { return albumId; }
    public void   setAlbumId(int v)                 { this.albumId = v; }
    public int    getUserId()                        { return userId; }
    public void   setUserId(int v)                  { this.userId = v; }
    public String getAlbumName()                    { return albumName; }
    public void   setAlbumName(String v)            { this.albumName = v == null ? null : v.trim(); }
    public String getDescription()                  { return description; }
    public void   setDescription(String v)          { this.description = v; }
    public String getCoverImageUrl()                { return coverImageUrl; }
    public void   setCoverImageUrl(String v)        { this.coverImageUrl = v; }
}
