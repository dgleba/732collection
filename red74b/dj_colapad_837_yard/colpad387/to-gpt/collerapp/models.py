from django.db import models

class SharedDocument(models.Model):
    room_name = models.CharField(max_length=255, unique=True)
    content = models.TextField(blank=True, default="")
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"{self.room_name} - Last updated: {self.updated_at}"
