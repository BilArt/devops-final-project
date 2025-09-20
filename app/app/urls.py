from django.http import HttpResponse
from django.urls import path
def health(_): return HttpResponse("ok")
urlpatterns = [path("", health), path("healthz/", health)]
