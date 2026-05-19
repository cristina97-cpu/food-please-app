from django.db import models

class Categoria(models.Model):
    nombre = models.CharField(max_length=100)

    def __str__(self):
        return self.nombre

class Producto(models.Model):
    nombre = models.CharField(max_length=100)
    descripcion = models.TextField(blank=True, null=True)
    precio = models.IntegerField()
    stock = models.IntegerField()
    stock_minimo_critico = models.IntegerField(default=5)  # Alerta si queda este número o menos
    categoria = models.ForeignKey(Categoria, on_delete=models.CASCADE, related_name='productos')

    # Propiedad inteligente para que Flutter detecte el Stock Crítico fácilmente
    @property
    def es_stock_critico(self):
        return self.stock <= self.stock_minimo_critico

    def __str__(self):
        return self.nombre

class Pedido(models.Model):
    # Estados exactos requeridos para el Administrador y Repartidor
    ESTADOS_CHOICES = [
        ('RECIBIDO', 'Recibido'),
        ('PREPARACION', 'En Preparación'),
        ('LISTO', 'Listo para Despacho'),
        ('CAMINO', 'En Camino'),
        ('ENTREGADO', 'Entregado'),
    ]
    
    cliente_nombre = models.CharField(max_length=150)
    direccion_entrega = models.CharField(max_length=255)
    fecha_creacion = models.DateTimeField(auto_now_add=True)
    estado = models.CharField(max_length=20, choices=ESTADOS_CHOICES, default='RECIBIDO')
    productos_pedido = models.ManyToManyField(Producto, through='DetallePedido')

    def __str__(self):
        return f"Pedido #{self.id} - {self.cliente_nombre} ({self.get_estado_display()})"

class DetallePedido(models.Model):
    pedido = models.ForeignKey(Pedido, on_delete=models.CASCADE)
    producto = models.ForeignKey(Producto, on_delete=models.CASCADE)
    cantidad = models.IntegerField()

    def __str__(self):
        return f"{self.cantidad}x {self.producto.nombre} en Pedido #{self.pedido.id}"