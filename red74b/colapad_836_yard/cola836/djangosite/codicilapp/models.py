from django.db import models

class CDocument(models.Model):
    cid = models.CharField(max_length=200, unique=True)  
    # content = models.TextField(default="# Start coding collaborating here...\n")
    content = models.TextField(    blank=True,    default="")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        pass

    def __str__(self):
        return f"Document {self.cid}"
