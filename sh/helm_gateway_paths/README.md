## .helm_gateway_paths

If you have built a django app on the django-container base (4.0.0 or greater) and
used django-production-chart helm templating in your cicd pipeline, then the small
script here can be used to pull all django app urls from your application and update
your helm values file's .gateway.paths settings to those specific urls.

The motivation is to filter all non-application requests at the kgateway boundary.

Have a good day.
