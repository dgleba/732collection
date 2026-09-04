import os
from django.core.asgi import get_asgi_application
from channels.routing import ProtocolTypeRouter, URLRouter
from channels.auth import AuthMiddlewareStack
import codicilapp.routing

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'djangoproj.settings')

# application = ProtocolTypeRouter({
    # "http": get_asgi_application(),
    # "websocket": AuthMiddlewareStack(
        # URLRouter(
            # codicilapp.routing.websocket_urlpatterns
        # )
    # ),
# })


import django
django.setup()   # ← load apps BEFORE importing routing

from channels.routing import ProtocolTypeRouter, URLRouter
import codicilapp.routing

application = ProtocolTypeRouter({
    "http": get_asgi_application(),
    "websocket": URLRouter(codicilapp.routing.websocket_urlpatterns),
})
