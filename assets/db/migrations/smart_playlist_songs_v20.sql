CREATE TABLE IF NOT EXISTS SmartPlaylistSongs (
    ServerId TEXT NOT NULL,
    UserId TEXT NOT NULL,
    Id TEXT NOT NULL,
    LibraryId TEXT NOT NULL,
    Songs TEXT NOT NULL,
    Seed INTEGER NOT NULL,
    RefreshedAt INTEGER NOT NULL,
    DefinedAt INTEGER NOT NULL,
    Matched INTEGER NOT NULL,
    Truncated INTEGER NOT NULL,
    PRIMARY KEY (ServerId, UserId, Id)
)
