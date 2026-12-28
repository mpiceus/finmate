param([int]$Users=10)
$ErrorActionPreference='Stop'
if($Users -lt 1 -or $Users -gt 200 -or !$env:PER_USER_PASSWORD){throw 'Set fixture password and users 1..200'}
if($env:PER_CONFIRM -ne 'testing-per' -or $env:PER_DB_HOST -ne 'ep-twilight-dawn-azbxop2m.c-3.ap-southeast-1.aws.neon.tech'){throw 'Pinned testing-per confirmation required.'}
$base='https://finmate-backend-per.onrender.com/api/v1'
$rows=@()
for($i=1;$i -le $Users;$i++){
$email='per-v2-{0:000}@example.com' -f $i
$r=Invoke-RestMethod -Method Post -Uri "$base/auth/login" -ContentType 'application/json' -Body (@{email=$email;password=$env:PER_USER_PASSWORD}|ConvertTo-Json)
$h=@{Authorization="Bearer $($r.data.token)"}
$a=Invoke-RestMethod -Uri "$base/accounts" -Headers $h
$c=Invoke-RestMethod -Uri "$base/categories" -Headers $h
$account=@($a.data.accounts | Where-Object account_name -eq 'PER Cash')[0]
$category=@($c.data.categories | Where-Object category_name -eq 'PER Salary')[0]
if(!$r.data.token -or !$account.account_id -or !$category.category_id){throw 'Unexpected API response; inspect contract without printing token'}
$rows += [pscustomobject]@{email=$email;token=$r.data.token;account_id=$account.account_id;category_id=$category.category_id}
Start-Sleep -Seconds 7
}
$rows | Export-Csv -Path "$PSScriptRoot/tokens.csv" -NoTypeInformation -Encoding ASCII
