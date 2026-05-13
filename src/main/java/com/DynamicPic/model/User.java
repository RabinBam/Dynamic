package com.DynamicPic.model;

public class User {
    private int    userId;
    private String firstName;
    private String lastName;
    private String email;
    private String password;
    private String role;

    public int    getUserId()                    { return userId; }
    public void   setUserId(int userId)          { this.userId = userId; }
    public String getFirstName()                 { return firstName; }
    public void   setFirstName(String v)         { this.firstName = v; }
    public String getLastName()                  { return lastName; }
    public void   setLastName(String v)          { this.lastName = v; }
    public String getEmail()                     { return email; }
    public void   setEmail(String v)             { this.email = v == null ? null : v.trim(); }
    public String getPassword()                  { return password; }
    public void   setPassword(String v)          { this.password = v; }
    public String getRole()                      { return role; }
    public void   setRole(String v)              { this.role = v == null ? null : v.trim(); }
}
