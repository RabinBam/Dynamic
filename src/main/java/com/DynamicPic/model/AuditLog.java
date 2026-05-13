package com.DynamicPic.model;

import java.sql.Timestamp;

public class AuditLog {
    private int       logId;
    private int       userId;
    private String    userEmail;
    private String    actionDetails;
    private Timestamp logTime;

    public int       getLogId()                          { return logId; }
    public void      setLogId(int v)                     { this.logId = v; }
    public int       getUserId()                         { return userId; }
    public void      setUserId(int v)                    { this.userId = v; }
    public String    getUserEmail()                      { return userEmail; }
    public void      setUserEmail(String v)              { this.userEmail = v; }
    public String    getActionDetails()                  { return actionDetails; }
    public void      setActionDetails(String v)          { this.actionDetails = v; }
    public Timestamp getLogTime()                        { return logTime; }
    public void      setLogTime(Timestamp v)             { this.logTime = v; }
}
