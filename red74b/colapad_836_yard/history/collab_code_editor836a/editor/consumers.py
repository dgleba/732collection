import json
from channels.generic.websocket import AsyncWebsocketConsumer

# In-memory global state tracking text content per room channel
ROOM_STATES = {}

class EditorConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        self.room_name = self.scope['url_route']['kwargs']['room_name']
        self.room_group_name = f'editor_{self.room_name}'

        if self.room_name not in ROOM_STATES:
            ROOM_STATES[self.room_name] = "# Start coding collaborating here...\n"

        await self.channel_layer.group_add(self.room_group_name, self.channel_name)
        await self.accept()

        # Send initial full text payload to the connecting editor instance
        await self.send(text_data=json.dumps({
            'type': 'init',
            'text': ROOM_STATES[self.room_name]
        }))

    async def disconnect(self, close_code):
        await self.channel_layer.group_discard(self.room_group_name, self.channel_name)

    async def receive(self, text_data):
        data = json.loads(text_data)
        
        if data['type'] == 'change':
            from_idx = data['from']
            to_idx = data['to']
            insert_text = data['text']
            
            # Sync character positions relative to server state cache
            current_text = ROOM_STATES.get(self.room_name, "")
            updated_text = current_text[:from_idx] + insert_text + current_text[to_idx:]
            ROOM_STATES[self.room_name] = updated_text

            # Send delta changes to all alternative active sockets in the channel group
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
