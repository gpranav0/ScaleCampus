# Send load to the hotel demo with k6

This test sends one read-only request per iteration to the AWS hotel app's database-backed health endpoint. It does not create accounts, bookings or payments. The script accepts the default Sydney demo load balancer hostname and uses a bounded request rate.

## Run from the desktop shortcut

When the AWS demo is running and both targets are healthy, double-click **Send Load to AWS Hotel Demo** on the desktop or in [Shortcuts](../Shortcuts). Paste the HTTP URL printed by Start, review the destination, and type `yes` to send the default load. The shortcut also accepts the URL with `/login.html` at the end. Press **Ctrl+C** to stop early. Use **Stop AWS Hotel Demo** after collecting evidence to tear down the resources.

## Run from PowerShell

1. Open PowerShell. On this laptop, k6 is installed per user at the path shown below. On another laptop, install [k6 for Windows](https://grafana.com/docs/k6/latest/set-up/install-k6/) and use its executable path.
2. On test day, double-click **Start AWS Hotel Demo**, wait for the website URL, and verify that both targets are healthy in the AWS Sydney console.
3. Run the following commands. Paste the URL printed by Start. The script accepts the base URL, so remove `/login.html` if it is included.

   ```powershell
   cd 'C:\Users\Dell\Documents\y2-2\projects\cias\Load Testing'
   $env:DEMO_URL = Read-Host 'Paste the AWS demo URL without /login.html'
   $k6 = "$env:LOCALAPPDATA\Programs\Grafana\k6\k6.exe"
   & $k6 run .\hotel-load.js
   ```

The default run starts at 5 requests per second, ramps to 40, holds there for six minutes and then ramps down. Press Ctrl+C to end the test early. If average CPU stays below the scaling target and the app is healthy, you can try a higher rate on the same demo stack:

```powershell
$env:PEAK_RPS = '80'
& $k6 run .\hotel-load.js
```

## What to show in AWS

- **Traffic** — Open **EC2 → Load Balancers → hotel-cias → Monitoring**. Show CloudWatch `RequestCount` with the **Sum** statistic.
- **Scaling** — Open **EC2 → Auto Scaling Groups → hotel-cias → Monitoring** and **Activity**. Check average CPU and the number of in-service instances. The policy targets 30% average CPU and the group can grow from two to three instances.
- **Recovery after load** — Once k6 finishes, give CloudWatch and Auto Scaling time to react. Record when the group returns to two instances if a scale-out occurred.
- **k6 summary** — Record `http_req_duration` p95, `http_req_failed`, and any `dropped_iterations`. Dropped iterations mean k6 could not start some scheduled requests. Save screenshots and output in the CIAS Evidence folder.

This test measures a small database read. A traffic spike can show up clearly in RequestCount while remaining too light to trigger CPU-based scaling. If that happens, report the traffic you achieved and the observed instance count. A follow-up test with a representative signed-in workload can exercise more of the app.

When you finish collecting evidence, run **Stop AWS Hotel Demo** and confirm teardown. Stopping k6 stops traffic. The AWS resources remain deployed until you tear down the demo.
