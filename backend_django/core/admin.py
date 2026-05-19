from django.contrib import admin
from .models import Categoria, Producto, Pedido, DetallePedido

# Esto nos permitirá ver las alertas de stock crítico directo en la lista del panel
@admin.register(Producto)
class ProductoAdmin(admin.ModelAdmin):
    list_display = ('nombre', 'precio', 'stock', 'stock_minimo_critico', 'es_stock_critico')
    list_filter = ('categoria',)

admin.site.register(Categoria)
admin.site.register(Pedido)
admin.site.register(DetallePedido)