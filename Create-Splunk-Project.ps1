
$root = "$env:USERPROFILE\Desktop\Splunk-SOC-Security-Monitoring"

$folders = @(
    "dashboard",
    "queries",
    "configuration",
    "reports",
    "screenshots"
)

New-Item -ItemType Directory -Force -Path $root | Out-Null

foreach ($folder in $folders) {
    New-Item -ItemType Directory -Force -Path "$root\$folder" | Out-Null
}

# README.md
@'
# Splunk SOC Security Monitoring Dashboard

![SIEM](https://img.shields.io/badge/SIEM-Splunk-blue)
![Project](https://img.shields.io/badge/Project-SOC%20Monitoring-green)
![Level](https://img.shields.io/badge/Level-Beginner-success)

## Project Overview

A beginner-friendly Security Operations Center (SOC) project
using Splunk Enterprise to monitor Windows Security Events.

## Objectives
- Monitor failed login attempts.
- Monitor successful logins.
- Detect potential brute-force activity.
- Monitor account lockouts.
- Visualize authentication activity.
- Support security investigations.

## Technologies
- Splunk Enterprise
- Windows 11
- Windows Security Event Logs
- SPL
- GitHub

## Architecture

Windows 11
    |
Windows Security Event Logs
    |
Splunk Enterprise
    |
SPL Detection Queries
    |
SOC Security Dashboard
    |
Incident Investigation

## Windows Event IDs

| Event ID | Description |
|---|---|
| 4624 | Successful login |
| 4625 | Failed login |
| 4634 | Logoff |
| 4672 | Special privileges assigned |
| 4740 | Account lockout |

## Dashboard Features
1. Failed Login Monitoring
2. Successful Login Monitoring
3. Potential Brute Force Detection
4. Account Lockout Monitoring
5. Authentication Trends

## Installation

1. Install Splunk Enterprise on Windows.
2. Configure Windows Security Event Log collection.
3. Configure the input using configuration/inputs.conf.
4. Verify events in Splunk Search & Reporting.
5. Import dashboard/soc_dashboard.xml.
6. Test the SPL queries in the queries folder.
7. Add actual screenshots to the screenshots folder.

## Repository Structure

- dashboard/ : Dashboard XML
- queries/ : SPL detection searches
- configuration/ : Event collection configuration
- reports/ : Incident investigation report
- screenshots/ : Actual project screenshots

## Important

This repository contains project templates and detection logic.
Actual results depend on the Windows logs collected in your lab.

No real security incident is claimed by this project.
Only monitor systems you own or are authorized to monitor.

## Skills Demonstrated

- SIEM Monitoring
- Windows Event Log Analysis
- SPL Query Writing
- Authentication Monitoring
- Security Incident Investigation
- Brute Force Detection

## Author

Beginner SOC Analyst Portfolio Project
'@ | Set-Content "$root\README.md" -Encoding UTF8

# Failed logins
@'
index=main sourcetype="WinEventLog:Security" EventCode=4625
| stats count by host, TargetUserName
| sort - count
'@ | Set-Content "$root\queries\failed_logins.spl" -Encoding UTF8

# Successful logins
@'
index=main sourcetype="WinEventLog:Security" EventCode=4624
| stats count by host, TargetUserName
| sort - count
'@ | Set-Content "$root\queries\successful_logins.spl" -Encoding UTF8

# Brute force detection
@'
index=main sourcetype="WinEventLog:Security" EventCode=4625
| stats count as failed_attempts by IpAddress, TargetUserName
| where failed_attempts >= 5
| sort - failed_attempts
'@ | Set-Content "$root\queries\brute_force_detection.spl" -Encoding UTF8

# Account lockouts
@'
index=main sourcetype="WinEventLog:Security" EventCode=4740
| stats count by TargetUserName, host
| sort - count
'@ | Set-Content "$root\queries\account_lockouts.spl" -Encoding UTF8

# Login trends
@'
index=main sourcetype="WinEventLog:Security" (EventCode=4624 OR EventCode=4625)
| eval Login_Status=if(EventCode=4624,"Success","Failure")
| timechart span=1h count by Login_Status
'@ | Set-Content "$root\queries\login_trends.spl" -Encoding UTF8

# Splunk inputs.conf
@'
[WinEventLog://Security]
disabled = 0
index = main
renderXml = true
'@ | Set-Content "$root\configuration\inputs.conf" -Encoding UTF8

# Dashboard XML
@'
<dashboard version="1.1">
  <label>SOC Security Monitoring Dashboard</label>
  <description>Windows Security Event Monitoring</description>

  <row>
    <panel>
      <title>Failed Login Attempts</title>
      <single>
        <search>
          <query>index=main sourcetype="WinEventLog:Security" EventCode=4625 | stats count</query>
        </search>
      </single>
    </panel>
    <panel>
      <title>Successful Logins</title>
      <single>
        <search>
          <query>index=main sourcetype="WinEventLog:Security" EventCode=4624 | stats count</query>
        </search>
      </single>
    </panel>
    <panel>
      <title>Account Lockouts</title>
      <single>
        <search>
          <query>index=main sourcetype="WinEventLog:Security" EventCode=4740 | stats count</query>
        </search>
      </single>
    </panel>
  </row>

  <row>
    <panel>
      <title>Failed Logins by User</title>
      <table>
        <search>
          <query>index=main sourcetype="WinEventLog:Security" EventCode=4625 | stats count by TargetUserName, host | sort - count</query>
        </search>
      </table>
    </panel>
  </row>

  <row>
    <panel>
      <title>Potential Brute Force Indicators</title>
      <table>
        <search>
          <query>index=main sourcetype="WinEventLog:Security" EventCode=4625 | stats count as failed_attempts by IpAddress, TargetUserName | where failed_attempts &gt;= 5 | sort - failed_attempts</query>
        </search>
      </table>
    </panel>
  </row>

  <row>
    <panel>
      <title>Authentication Activity Over Time</title>
      <chart>
        <search>
          <query>index=main sourcetype="WinEventLog:Security" (EventCode=4624 OR EventCode=4625) | eval Login_Status=if(EventCode=4624,"Success","Failure") | timechart span=1h count by Login_Status</query>
        </search>
        <option name="charting.chart">line</option>
        <option name="charting.legend.placement">bottom</option>
      </chart>
    </panel>
  </row>
</dashboard>
'@ | Set-Content "$root\dashboard\soc_dashboard.xml" -Encoding UTF8

# Incident report
@'
# Security Incident Investigation Report

## Incident Title
Repeated Failed Login Attempts

## Incident Type
Suspicious Authentication Activity

## Severity
Medium - Pending Investigation

## Detection Source
Splunk SIEM Dashboard

## Detection Event
Windows Security Event ID 4625

## Investigation Steps
1. Review failed authentication events.
2. Identify affected user accounts.
3. Review source IP addresses where available.
4. Compare failed and successful login activity.
5. Check account lockout events.
6. Review the event timeline.

## Indicators to Investigate
- Repeated authentication failures.
- Unexpected source IP addresses.
- Multiple affected accounts.
- Unusual login times.
- Successful login following repeated failures.

## Recommended Actions
- Validate activity with the account owner.
- Review account security.
- Escalate confirmed suspicious activity.
- Follow organizational incident response procedures.

## Conclusion
This is an investigation template, not a confirmed security incident.
Additional evidence is required before declaring a compromise.

## Evidence
Add actual Splunk screenshots and event records here.

## Status
Pending practical lab testing.
'@ | Set-Content "$root\reports\incident_report.md" -Encoding UTF8

# Screenshots instructions
@'
# Project Screenshots

Add your actual screenshots here:

1. Splunk home page.
2. Windows Security Event Viewer.
3. Failed login search results.
4. Successful login search results.
5. Final SOC monitoring dashboard.
6. Detection investigation results.

Do not add fabricated screenshots or investigation results.
'@ | Set-Content "$root\screenshots\README.md" -Encoding UTF8

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "  SPLUNK SOC PROJECT CREATED SUCCESSFULLY" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Project location:"
Write-Host $root -ForegroundColor Cyan
Write-Host ""
Write-Host "You can now upload this folder to GitHub."
Write-Host ""

Start-Process explorer.exe $root
