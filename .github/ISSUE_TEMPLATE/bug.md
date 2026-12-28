---
name: Bug report
about: The scrape failed, or the data it wrote is wrong
title: ""
labels: bug
---

**What happened**

**What you expected**

**The run**
Link to the failed run, if there is one. The step name matters: a failure at "Install packages"
is a different problem from one at "Run script".

**What the page returns now**
If the failure is in the scrape, paste the output of:

```sh
curl -s -o /dev/null -w '%{http_code}\n' -A 'Mozilla/5.0' https://goldprice.org/cryptocurrency-price
```

A 403 there means the request was refused, not that the network failed.
