# ejemplos/python/consulta.py · SDK oficial `mcp` 2.2.0
import asyncio, os
from mcp import ClientSession
from mcp.client.streamable_http import streamable_http_client, create_mcp_http_client

URL = os.environ["DW_URL"]            # https://<cliente>.ia.dataoil.com.ar/mcp
TOKEN = os.environ["DW_TOKEN"]        # dwai_...

async def main():
    # El http_client que se pasa lo cierra quien lo crea, no el SDK.
    async with create_mcp_http_client(headers={"Authorization": f"Bearer {TOKEN}"}) as http:
        async with streamable_http_client(URL, http_client=http) as (read, write):
            async with ClientSession(read, write) as s:
                await s.initialize()
                print([t.name for t in (await s.list_tools()).tools])
                r = await s.call_tool("contexto_estacion", {})
                print(r.structured_content)

asyncio.run(main())
