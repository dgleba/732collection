from django.urls import re_path
from . import consumers

websocket_urlpatterns = [
    re_path(r'ws/editor/(?P<cid>[\w_]+)/$', consumers.EditorConsumer.as_asgi()),
]
