from pedido import PedidoInvalido, importe_final

CASOS = [
    ("1. Pedido pequeño",            [("20.00", 2)], False, "44.95"),
    ("2. Supera el umbral",          [("20.00", 3)], False, "60.00"),
    ("3. Socio, cae bajo el umbral", [("55.00", 1)], True,  "54.45"),
    ("4. Justo 50 €",                [("25.00", 2)], False, "54.95"),
    ("5. Socio con céntimos",        [("3.33", 3)],  True,  "13.94"),
    ("6. Pedido vacío",              [],             False, "error"),
    ("7. Cantidad negativa",         [("20.00", -1)], False, "error"),
]

for nombre, lineas, socio, esperado in CASOS:
    try:
        obtenido = str(importe_final(lineas, socio))
    except PedidoInvalido:
        obtenido = "error"
    marca = "OK" if obtenido == esperado else "FALLA"
    print(f"{nombre:30} esperado={esperado:6} obtenido={obtenido:6} {marca}")