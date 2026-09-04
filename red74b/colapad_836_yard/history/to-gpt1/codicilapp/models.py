from django.db import models

class CDocument(models.Model):
    cid = models.CharField(max_length=100, unique=True)  # Fixed here
    content = models.TextField(default="# Start coding collaborating here...\n")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'cdocument'

    def __str__(self):
        return f"Document {self.cid}"
