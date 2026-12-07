# AfyaLink backend

## Run locally

1. Install PostgreSQL with the PostGIS extension and create the `afyalink_db`
   database.
2. Create and activate a Python virtual environment, then install the
   dependencies:

   ```bash
   python -m pip install -r requirements.txt
   ```

3. Export the settings shown in `.env.example`. Live video triage also needs a
   LiveKit server and its API credentials.
4. Start the API from this directory:

   ```bash
   uvicorn main:app --reload
   ```

The API starts at `http://127.0.0.1:8000`. Its OpenAPI page is available at
`/docs`.

`DATABASE_URL` can point to any PostgreSQL database with PostGIS enabled. The
startup hook creates the tables and makes `users.phone_number` nullable so an
emergency caller can request help without signing in.
