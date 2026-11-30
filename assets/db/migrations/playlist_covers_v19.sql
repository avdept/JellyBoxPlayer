CREATE TABLE IF NOT EXISTS PlaylistCovers (
    ServerId TEXT NOT NULL,
    UserId TEXT NOT NULL,
    PlaylistId TEXT NOT NULL,
    Design TEXT NOT NULL,
    UpdatedAt INTEGER NOT NULL,
    PRIMARY KEY (ServerId, UserId, PlaylistId)
)
