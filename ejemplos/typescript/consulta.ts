// ejemplos/typescript/consulta.ts · @modelcontextprotocol/client 2.0.0 · ESM ("type": "module"), Node ≥ 22.18 (ejecuta .ts nativo) o `npx tsx consulta.ts` en Node 20
import { Client, StreamableHTTPClientTransport } from "@modelcontextprotocol/client";

const transport = new StreamableHTTPClientTransport(new URL(process.env.DW_URL!), {
  requestInit: { headers: { Authorization: `Bearer ${process.env.DW_TOKEN}` } },
});
const client = new Client({ name: "ejemplo-datawallet", version: "1.0.0" });
await client.connect(transport);
console.log((await client.listTools()).tools.map(t => t.name));
console.log((await client.callTool({ name: "contexto_estacion", arguments: {} })).structuredContent);
await client.close();   // sin esto el proceso no termina
