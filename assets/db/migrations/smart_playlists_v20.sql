CREATE TABLE IF NOT EXISTS SmartPlaylists (
    ServerId TEXT NOT NULL,
    UserId TEXT NOT NULL,
    Id TEXT NOT NULL,
    Name TEXT NOT NULL,
    Rules TEXT NOT NULL,
    Refresh TEXT NOT NULL,
    CreatedAt INTEGER NOT NULL,
    UpdatedAt INTEGER NOT NULL,
    PRIMARY KEY (ServerId, UserId, Id)
)
