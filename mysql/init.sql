CREATE TABLE IF NOT EXISTS users (
  username VARCHAR(250) NOT NULL,
  password VARCHAR(250) NOT NULL,
  server   VARCHAR(250) NOT NULL,
  PRIMARY KEY (username, server)
);

