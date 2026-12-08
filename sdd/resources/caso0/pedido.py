from decimal import Decimal, ROUND_HALF_UP

DESCUENTO_CLUB = Decimal("0.10")
UMBRAL_ENVIO = Decimal("50.00")
COSTE_ENVIO = Decimal("4.95")


class PedidoInvalido(ValueError):
    """El pedido no cumple las condiciones de la spec."""


def importe_final(lineas, es_socio=False):
    """Importe final de un pedido según la spec del caso 0.

    lineas: lista de tuplas (precio_unitario, cantidad), con el precio como texto o Decimal.
    """
    if not lineas:                                          # Pedido vacío
        raise PedidoInvalido("El pedido no tiene líneas")
    subtotal = Decimal("0")
    for precio, cantidad in lineas:
        precio = Decimal(str(precio))
        if cantidad <= 0 or precio < 0:                     # Líneas no válidas
            raise PedidoInvalido(f"Línea no válida: {precio} x {cantidad}")
        subtotal += precio * cantidad                       # Subtotal
    if es_socio:                                            # Descuento de socios
        subtotal -= subtotal * DESCUENTO_CLUB
    envio = Decimal("0") if subtotal > UMBRAL_ENVIO else COSTE_ENVIO   # Coste de envío
    return (subtotal + envio).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)  # Redondeo