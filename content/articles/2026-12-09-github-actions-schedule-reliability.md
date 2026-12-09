---
tags: workflow
summary: With a median delay of almost eight hours, you really can't depend on scheduled GitHub Actions to run on time.
---

# Don’t rely on scheduled GitHub Actions for anything important

One of the challenges with a static website is automatically and periodically updating content. In my case, the GitHub stars count on my [open source projects](/open-source/), but for other sites it could be comments on articles. Anything that's not dynamically fetched but baked into the static HTML pages, and which you want to keep up to date by rebuilding the site on a schedule.

One month ago I started using the [scheduled actions](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule) feature of GitHub, to automatically run the action that updates the stars:

```yaml title=".github/workflows/stars.yml"
name: Update GitHub stars
on:
  schedule:
    - cron: "17 5,17 * * *"
# ...
```

This action is supposed to run twice a day, at 5:17 and 17:17 UTC. And man, GitHub is completely unable to stick to any sort of schedule, at all.

Their docs are upfront about it, but severely undersell the problem:

> The `schedule` event can be delayed during periods of high loads of GitHub Actions workflow runs. High load times include the start of every hour. If the load is sufficiently high enough, some queued jobs may be dropped.

It *can* be delayed? Oh please, out of 56 scheduled jobs, only 1 ran within 30 minutes of its scheduled time. The median delay is a whopping 7 hours and 48 minutes, with the longest delay clocking at a very impressive 11 hours and 46 minutes! And six of the jobs never ran at all. Great stuff.

This is insane, right? How can a big company such as GitHub, which is owned by Microsoft, not run actions on a schedule? The even weirder thing is that if you run the schedule somewhere else (for example in Coolify) and trigger these actions via webhook events, they run just fine. So GitHub has the capacity to run the jobs, they just can't stick to a schedule if their lives depended on it.

I wanted to tell GitHub support about this extreme unreliability, but it's actually quite difficult to contact them. I finally managed and got the following automated reply: 

> Thank you for reaching out to GitHub Support. After reviewing your account and the nature of your request, the support resources currently available to you are GitHub Community Discussions, GitHub Docs, and GitHub Skills. Because these support options are self-service resources, we'll be closing this ticket at this time.

Wait, what? So as a free user I can't contact support, not even to report a problem? Wow. But luckily (and unexpectedly) I did get a follow-up from a human:

> We are currently aware of a known, platform-side issue affecting the schedule service. Since late May 2026, scheduled workflows have been experiencing delays ranging from minutes to several hours, and when scheduler load is high enough, some queued runs are dropped entirely rather than just delayed. This is documented behavior for the trigger. Our engineering team has confirmed this as a platform-side limitation in how scheduled runs are queued and prioritized, and improvements are in progress, though I am unable to share an ETA.

How the hell is this not fixed yet when it's been a problem since May? And no way the delays range from "minutes to several hours". If it was just minutes I wouldn't be so shocked at the state of their infrastructure. The shortest delay I've seen was 25 minutes, and again, the median delay is almost eight hours.

So yeah, don't rely on GitHub schedules for anything important.