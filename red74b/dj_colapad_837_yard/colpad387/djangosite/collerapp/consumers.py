import base64
from channels.generic.websocket import AsyncWebsocketConsumer

class CollabConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        self.room_name = self.scope['url_route']['kwargs']['room_name']
        self.room_group_name = f'collab_{self.room_name}'

        await self.channel_layer.group_add(
            self.room_group_name,
            self.channel_name
        )
        await self.accept()

    async def disconnect(self, close_code):
        await self.channel_layer.group_discard(
            self.room_group_name,
            self.channel_name
        )

    async def receive(self, text_data=None, bytes_data=None):
        if bytes_data:
            # Convert raw binary/memoryviews to a safe ASCII string for the channel layer
            b64_payload = base64.b64encode(bytes_data).decode('utf-8')
            
            await self.channel_layer.group_send(
                self.room_group_name,
                {
                    'type': 'forward_binary',
                    'payload': b64_payload,
                    'sender_channel_name': self.channel_name
                }
            )

    async def forward_binary(self, event):
        sender = event['sender_channel_name']

        # Only propagate to other connected peers in the room
        if self.channel_name != sender:
            # Decode back to native binary format right before delivery
            bytes_data = base64.b64decode(event['payload'])
            await self.send(bytes_data=bytes_data)
