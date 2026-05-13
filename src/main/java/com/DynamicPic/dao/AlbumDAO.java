package com.DynamicPic.dao;

import java.sql.*;
import java.util.*;
import com.DynamicPic.model.Album;

public class AlbumDAO {

    public List<Album> findAlbumsByUserId(int userId) {
        List<Album> list = new ArrayList<>();
        String sql = "SELECT album_id,album_name,description,cover_image_url,user_id FROM albums WHERE user_id=? ORDER BY album_id DESC";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) list.add(map(rs)); }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public Album findAlbumById(int albumId) {
        String sql = "SELECT album_id,album_name,description,cover_image_url,user_id FROM albums WHERE album_id=?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, albumId);
            try (ResultSet rs = ps.executeQuery()) { if (rs.next()) return map(rs); }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    public int createAlbum(Album album) {
        String sql = "INSERT INTO albums(album_name,description,cover_image_url,user_id) VALUES(?,?,?,?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, album.getAlbumName());
            ps.setString(2, album.getDescription());
            ps.setString(3, album.getCoverImageUrl());
            ps.setInt(4, album.getUserId());
            if (ps.executeUpdate() > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) { if (keys.next()) return keys.getInt(1); }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return -1;
    }

    public boolean updateAlbum(Album album) {
        String sql = "UPDATE albums SET album_name=?,description=?,cover_image_url=? WHERE album_id=? AND user_id=?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, album.getAlbumName());
            ps.setString(2, album.getDescription());
            ps.setString(3, album.getCoverImageUrl());
            ps.setInt(4, album.getAlbumId());
            ps.setInt(5, album.getUserId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    public boolean deleteAlbum(int albumId, int ownerId) {
        String sql = "DELETE FROM albums WHERE album_id=? AND user_id=?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, albumId); ps.setInt(2, ownerId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    public int countAlbumsByUser(int userId) {
        String sql = "SELECT COUNT(*) FROM albums WHERE user_id=?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) { if (rs.next()) return rs.getInt(1); }
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    private Album map(ResultSet rs) throws Exception {
        Album a = new Album();
        a.setAlbumId(rs.getInt("album_id"));
        a.setAlbumName(rs.getString("album_name"));
        a.setDescription(rs.getString("description"));
        a.setCoverImageUrl(rs.getString("cover_image_url"));
        a.setUserId(rs.getInt("user_id"));
        return a;
    }
}
