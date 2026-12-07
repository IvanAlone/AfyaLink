# AfyaLink backend

## Run locally

1. Install PostgreSQL with PostGIS and create the `afyalink_db` database.
2. Enable PostGIS once as a PostgreSQL administrator. From this directory, run:

   ```bash
   sudo -u postgres psql -d afyalink_db -f database/enable_postgis.sql
   ```

   The application database user only needs normal access after this step.
3. Create and activate a Python virtual environment, then install the
   dependencies:

   ```bash
   python -m pip install -r requirements.txt
   ```

4. Configure `.env` from `.env.example`. Live video triage also needs a
   LiveKit server and its API credentials.
5. Start the API from this directory:

   ```bash
   uvicorn main:app --reload
   ```

The API starts at `http://127.0.0.1:8000`. Its OpenAPI page is available at
`/docs`.

Backend and API request logs are written to `.logs` in this directory and also
shown in the terminal. The file rotates at 5 MB and keeps four older files;
`.logs*` is ignored by Git. Set `LOG_LEVEL` (for example, `DEBUG` or `WARNING`)
to change the logging level. Request entries include the URL path, response
status, and duration, but omit query strings and request bodies.

The backend reads `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_HOST`,
`POSTGRES_PORT`, and `POSTGRES_DB` from `.env` to build its async PostgreSQL
connection. You can instead set `DATABASE_URL` when deploying. PostGIS uses the
same database connection; it does not have a separate username or password.
The startup hook creates the application tables and makes `users.phone_number`
nullable so an emergency caller can request help without signing in.
