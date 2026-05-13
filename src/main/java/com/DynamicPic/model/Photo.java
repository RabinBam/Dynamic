package com.DynamicPic.model;

public class Photo {
    private int    photoId;
    private int    albumId;
    private String title;
    private String filePath;
    private String aperture;
    private String shutterSpeed;
    private String iso;
    private String focalLength;
    private String locationTag;

    public int    getPhotoId()                    { return photoId; }
    public void   setPhotoId(int v)               { this.photoId = v; }
    public int    getAlbumId()                    { return albumId; }
    public void   setAlbumId(int v)               { this.albumId = v; }
    public String getTitle()                      { return title; }
    public void   setTitle(String v)              { this.title = v; }
    public String getFilePath()                   { return filePath; }
    public void   setFilePath(String v)           { this.filePath = v; }
    public String getAperture()                   { return aperture; }
    public void   setAperture(String v)           { this.aperture = v; }
    public String getShutterSpeed()               { return shutterSpeed; }
    public void   setShutterSpeed(String v)       { this.shutterSpeed = v; }
    public String getIso()                        { return iso; }
    public void   setIso(String v)                { this.iso = v; }
    public String getFocalLength()                { return focalLength; }
    public void   setFocalLength(String v)        { this.focalLength = v; }
    public String getLocationTag()                { return locationTag; }
    public void   setLocationTag(String v)        { this.locationTag = v; }
}
