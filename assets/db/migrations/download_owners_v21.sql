CREATE TABLE IF NOT EXISTS DownloadOwners (
    ServerId TEXT NOT NULL,
    UserId TEXT NOT NULL,
    Kind TEXT NOT NULL,
    ItemId TEXT NOT NULL,
    PRIMARY KEY (ServerId, UserId, Kind, ItemId)
)
