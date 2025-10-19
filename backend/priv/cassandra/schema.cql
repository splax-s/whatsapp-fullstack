USE whatsapp;

CREATE TABLE IF NOT EXISTS messages_by_chat (
  chat_id text,
  message_id uuid,
  sender_id uuid,
  content text,
  type text,
  timestamp timestamp,
  status text,
  PRIMARY KEY ((chat_id), message_id)
) WITH CLUSTERING ORDER BY (message_id DESC);

CREATE TABLE IF NOT EXISTS group_messages_by_group (
  group_id text,
  message_id uuid,
  sender_id uuid,
  content text,
  type text,
  timestamp timestamp,
  status text,
  PRIMARY KEY ((group_id), message_id)
) WITH CLUSTERING ORDER BY (message_id DESC);
