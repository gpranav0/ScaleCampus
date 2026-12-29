# Hotel Management AWS demo guide

## Before the review

1. Use the Windows laptop where the CIAS shortcuts and AOOP repository are set up. Connect to the network you'll present from. The Start shortcut restricts access to your current public IPv4 address.
2. Open the AWS Console and select **Asia Pacific (Sydney)**. Check your AWS plan or credits before deploying. The load balancer, EC2, NAT gateway, and database can incur charges once created.
3. Allow time before your review. In the rehearsal, PostgreSQL took roughly eight minutes to provision, followed by instance startup and health checks.
4. Use disposable credentials and fictional sample data. The default demo address is HTTP.

## Start the demo

1. In File Explorer, open [Shortcuts](../Shortcuts) and double-click [Start AWS Hotel Demo](../Shortcuts/Start%20AWS%20Hotel%20Demo.lnk). You can also use the Windows desktop copy.
2. Keep the PowerShell window open. If AWS asks you to sign in, finish the browser sign-in for the same account you use in the AWS Console. The script uses the `cias` AWS profile.
3. Review the Terraform preview. A clean rehearsal showed **37 to add, 0 to change, 0 to destroy**. Type `yes` and press Enter when you're ready to create the billable stack.
4. Wait for **Apply complete!** and the **Hotel website** URL. Open that URL as printed. A fresh deployment normally receives a different AWS hostname.
5. In **EC2 → Target Groups → hotel-cias → Targets**, verify that both targets show **Healthy**.

If the first apply fails with an Auto Scaling service-role error, wait for the AWS role to become available and run **Start** again to generate a fresh preview. Read the proposed actions before confirming. This resolved the first deployment attempt in the rehearsal.

## Open the AWS Console views

Use the **Asia Pacific (Sydney)** region. Open these views before sending load so you can show the baseline and then compare it with what happens during the test.

| What to show | Where to find it |
|---|---|
| Website traffic | **EC2 → Load Balancers → hotel-cias → Monitoring**. Find **RequestCount** and use **Sum** for requests per interval. |
| Average CPU | **EC2 → Auto Scaling Groups → hotel-cias → Monitoring**. Check **EC2 CPU utilization** for the group. |
| In-service instance count | In the same **Monitoring** view, look for **GroupInServiceInstances**. |
| Scaling decisions | In the same Auto Scaling group, open **Activity** to see when AWS launches or terminates an instance. |
| Target health | **EC2 → Target Groups → hotel-cias → Targets**. Show the two healthy targets before sending load. |

Point out the baseline of **two in-service instances**. The policy targets **30% average CPU** and the group can grow to **three instances**.

## Send load and show Auto Scaling

1. Double-click [Send Load to AWS Hotel Demo](../Shortcuts/Send%20Load%20to%20AWS%20Hotel%20Demo.lnk) from the CIAS Shortcuts folder or your desktop. Paste the **Hotel website** URL printed by Start. Check the destination and type `yes` to begin.
2. k6 starts at **5 requests per second**, ramps to **40**, holds for **6 minutes**, then ramps down. Keep the PowerShell window open for the final summary. Press **Ctrl+C** if you need to stop sending traffic early.
3. Go back to the load balancer's **Monitoring** tab. Give CloudWatch a minute or two to show the increase in **RequestCount**, then check average CPU and the in-service count.
4. If the group scales out, show the launch event under **Activity**. Then return to **Target Groups → Targets** and wait for the third target to show **Healthy**. The launch event can appear before the app is ready.
5. When k6 finishes, record **p95 response time**, **failed requests**, and any **dropped iterations**. If the group scaled out, keep the stack running long enough to observe scale-in and record when it returns to two instances.
6. If the instance count stays at two, report the observed traffic and CPU. The health endpoint is lightweight, so showing an increase in requests alone does not establish that Auto Scaling occurred.

## Capture evidence

1. Save the **RequestCount** graph, target health, Auto Scaling activity, and k6 summary in [Evidence](../Evidence).
2. To show that both targets served requests, use the **Instance health** URL from Start in a separate PowerShell window:

   ```powershell
   $healthUrl = Read-Host 'Paste the Instance health URL'
   1..16 | ForEach-Object { (Invoke-RestMethod $healthUrl).instance } |
     Group-Object | Select-Object Name,Count
   ```

   Capture the two hostnames and counts. The rehearsal returned eight requests per hostname.
3. If demonstrating **failure recovery**, terminate one demo EC2 instance and keep making requests to the same URL. Record when the replacement becomes healthy. A browser session on the terminated instance may require signing in again.
4. If demonstrating the app workflow, complete first-time hotel setup with fictional data and show sign-in or a sample booking.

If the site won't open, use the current **HTTP** URL as printed and check target health. A network change may put your browser outside the permitted IP. Running **Start** again from the new network previews the allowlist update.

## Stop the demo

1. If k6 is still running, press **Ctrl+C** in its window. Save your screenshots and any needed demo records before stopping. Teardown permanently deletes the temporary database, including its accounts and bookings.
2. Double-click [Stop AWS Hotel Demo](../Shortcuts/Stop%20AWS%20Hotel%20Demo.lnk) from [Shortcuts](../Shortcuts) or your Windows desktop. Reauthenticate if prompted.
3. Review the **destroy** preview and type `yes` only when you're ready to remove the demo resources.
4. Wait for **AWS demo stopped. Terraform state is empty.** The site may stop responding while AWS is still deleting the database and network, so wait for this final message.
5. The AWS URL is offline at that point. Previously incurred charges may still appear in AWS Billing. The separate Render site is outside the AWS demo stack.

## PowerShell fallback

If a shortcut cannot find the script, open PowerShell in the AOOP project folder and run the applicable command:

```powershell
.\infra\aws\demo.ps1 Start
.\infra\aws\demo.ps1 Stop
```

If the AOOP project is relocated, update the shortcut targets to point to the new location of `infra\aws\demo.ps1`.
