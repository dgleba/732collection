
from django.urls import re_path
from . import consumers

websocket_urlpatterns = [
    # The /? makes the trailing slash optional to catch both styles seamlessly
    re_path(r'^ws/collab/(?P<room_name>\w+)/?$', consumers.CollabConsumer.as_asgi()),
]

