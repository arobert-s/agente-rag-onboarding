# Pruebas (PowerShell, desde la carpeta del proyecto)

Para el editor de n8n usa `/webhook-test/...` (y pulsa "Listen for test event"); con el workflow activo usa `/webhook/...`.

## 1. Indexar documentos
```powershell
curl.exe -X POST http://localhost:5678/webhook-test/ingesta-documento -F "data=@docs\ejemplos\RRHH__Politica_vacaciones.txt" -F "area=RRHH" -F "archivo=RRHH__Politica_vacaciones"
curl.exe -X POST http://localhost:5678/webhook-test/ingesta-documento -F "data=@docs\ejemplos\TI__Alta_de_accesos.txt" -F "area=TI" -F "archivo=TI__Alta_de_accesos"
```
Subir el mismo archivo otra vez reemplaza los fragmentos anteriores (no duplica).

## 2. Consulta que el agente puede responder
```powershell
curl.exe -X POST http://localhost:5678/webhook-test/consulta-rag -H "Content-Type: application/json" --data-binary "@docs\ejemplos\q1_vacaciones.json"
```
## 3. Consulta que debe derivar (sin respaldo / sensible)
```powershell
curl.exe -X POST http://localhost:5678/webhook-test/consulta-rag -H "Content-Type: application/json" --data-binary "@docs\ejemplos\q2_derivar.json"
```
## 4. Entrada inválida (debe dar 400)
```powershell
curl.exe -X POST http://localhost:5678/webhook-test/consulta-rag -H "Content-Type: application/json" --data-binary "@docs\ejemplos\q3_invalida.json"
```
