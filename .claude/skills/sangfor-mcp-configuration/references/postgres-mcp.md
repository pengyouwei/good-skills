# PostgreSQL MCP Reference

Use this reference after loading `sangfor-mcp-configuration` when the requested MCP server is PostgreSQL.

## Server

Preferred package:

```bash
npm view @zeddotdev/postgres-context-server version description --json
```

Typical command:

```bash
DATABASE_URL='postgresql://<db_user>:<db_password>@<db_host>:<db_port>/<db_name>' \
  /path/to/sangfor-mcp-configuration/scripts/postgres-context-server.sh
```

This fork exposes a `query` tool that runs SQL inside a read-only transaction. Treat shared/dev/prod databases as read-only unless the user explicitly asks for writes and you intentionally choose a different MCP server.

For exact schema verification, prefer targeted `information_schema` queries. The server's generated schema text is useful context, but it should not be the sole source for migration acceptance checks.

Avoid `@modelcontextprotocol/server-postgres`; it is deprecated on npm.

## Codex Config

File: `~/.codex/config.toml`

```toml
[mcp_servers.postgres_example]
type = "stdio"
command = "/path/to/sangfor-mcp-configuration/scripts/postgres-context-server.sh"
args = []
startup_timeout_sec = 30

[mcp_servers.postgres_example.env]
DATABASE_URL = "postgresql://<db_user>:<db_password>@<db_host>:<db_port>/<db_name>"
```

Use a stable server name that identifies the database without exposing real names, for example `postgres_<database_alias>`.

After editing, restart Codex. MCP tools are loaded at session start; editing `config.toml` does not add tools to the current session.

## Cursor / Claude-Style JSON

```json
{
  "mcpServers": {
    "postgres_example": {
      "type": "stdio",
      "command": "/path/to/sangfor-mcp-configuration/scripts/postgres-context-server.sh",
      "args": [],
      "env": {
        "DATABASE_URL": "postgresql://<db_user>:<db_password>@<db_host>:<db_port>/<db_name>"
      }
    }
  }
}
```

## Gemini CLI JSON

Use the same server shape under the MCP server section supported by the active Gemini CLI settings file.

```json
{
  "mcpServers": {
    "postgres_example": {
      "type": "stdio",
      "command": "/path/to/sangfor-mcp-configuration/scripts/postgres-context-server.sh",
      "args": [],
      "env": {
        "DATABASE_URL": "postgresql://<db_user>:<db_password>@<db_host>:<db_port>/<db_name>"
      }
    }
  }
}
```

## Copilot CLI JSON

Copilot requires `tools`.

```json
{
  "mcpServers": {
    "postgres_example": {
      "type": "local",
      "command": "/path/to/sangfor-mcp-configuration/scripts/postgres-context-server.sh",
      "args": [],
      "env": {
        "DATABASE_URL": "postgresql://<db_user>:<db_password>@<db_host>:<db_port>/<db_name>"
      },
      "tools": ["*"]
    }
  }
}
```

## DSN Handling

- Prefer local agent config or environment variables for credentials.
- Never commit real DSNs, passwords, or tokens to the skill repository.
- Examples must use placeholders only. Do not include real IP addresses, internal hostnames, usernames, passwords, database names, DSNs, or tokens.
- URL-encode special characters in usernames/passwords.
- For repository-derived configs, cite the source file path but do not copy secrets into committed docs.

## Verification Queries

Use small read-only checks:

```sql
select current_database(), current_user;
select to_regclass('public.target_table');
select count(*) from information_schema.tables where table_schema = 'public';
```

For migration verification:

```sql
select to_regclass('public.table_name') as table_exists;
select column_name, data_type
from information_schema.columns
where table_schema = 'public' and table_name = 'table_name'
order by ordinal_position;
```

For queue-ingest validation, pair table checks with application logs or queue metrics; table row counts alone do not prove queue consumption semantics.
