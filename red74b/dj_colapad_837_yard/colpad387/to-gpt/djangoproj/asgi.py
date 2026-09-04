import os
from django.core.asgi import get_asgi_application
from channels.routing import ProtocolTypeRouter, URLRouter
from channels.auth import AuthMiddlewareStack
import collerapp.routing

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'djangoproj.settings')

application = ProtocolTypeRouter({
    "http": get_asgi_application(),
    "websocket": AuthMiddlewareStack(
        URLRouter(
            collerapp.routing.websocket_urlpatterns
        )
    ),
})
