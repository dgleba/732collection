import json
from channels.generic.websocket import AsyncWebsocketConsumer
from channels.db import database_sync_to_async
from .models import CDocument

class EditorConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        self.cid = self.scope['url_route']['kwargs']['cid']
        self.room_group_name = f'editor_{self.cid}'

        await self.channel_layer.group_add(self.room_group_name, self.channel_name)
        await self.accept()

        # Fetch baseline state dynamically on handshake connection
        current_content = await self.get_db_content()

        await self.send(text_data=json.dumps({
            'type': 'init',
            'text': current_content
        }))

    async def disconnect(self, close_code):
        await self.channel_layer.group_discard(self.room_group_name, self.channel_name)

    async def receive(self, text_data):
        data = json.loads(text_data)
        
        if data['type'] == 'change':
            from_idx = data['from']
            to_idx = data['to']
            insert_text = data['text']
            
            # Sync local transaction transformations upstream directly into 'cdocument'
            await self.update_db_content(from_idx, to_idx, insert_text)

            # Route mutation streams down to alternate active channel pairs
            await self.channel_layer.group_send(
                self.room_group_name,
                {
                    'type': 'broadcast_change',
                    'sender_channel_name': self.channel_name,
                    'change_data': data
                }
            )

    async def broadcast_change(self, event):
        if self.channel_name != event['sender_channel_name']:
            await self.send(text_data=json.dumps(event['change_data']))

    @database_sync_to_async
    def get_db_content(self):
        try:
            return CDocument.objects.get(cid=self.cid).content
        except CDocument.DoesNotExist:
            return ""

    @database_sync_to_async
    def update_db_content(self, from_idx, to_idx, insert_text):
        try:
            doc = CDocument.objects.get(cid=self.cid)
            current_text = doc.content
            updated_text = current_text[:from_idx] + insert_text + current_text[to_idx:]
            doc.content = updated_text
            doc.save()
        except CDocument.DoesNotExist:
            pass
