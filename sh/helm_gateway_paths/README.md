## update_gateway_paths.sh

If you have built a django app on the [django-container](https://github.com/uw-it-aca/django-container) base (4.0.1 or greater) and
use [django-production-chart](https://github.com/uw-it-aca/django-production-chart) helm templating in your cicd pipeline, then the small
script here can be used to pull all django app urls from your application and insert
them into your helm values file's .gateway.paths.

The motivation is to filter all non-application requests at the kgateway boundary.

Invoke the script with something like:

```console
   # update_gateway_paths.sh <django-app-image> <helm-values-file>
```

The script will report its progress and upon successful completion leave you with
an updated `<helm-values-file>`.

Have a good day.
