$body = '{"model":"Qwen/Qwen3-14B-AWQ","messages":[{"role":"user","content":"Hello, please introduce yourself"}]}'

$result = Invoke-RestMethod -Uri http://localhost:8000/v1/chat/completions `
    -Method Post `
    -ContentType "application/json; charset=utf-8" `
    -Body $body

$result | ConvertTo-Json -Depth 5
