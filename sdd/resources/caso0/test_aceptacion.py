import pytest

from pedido import PedidoInvalido, importe_final

CASOS_VALIDOS = [
    pytest.param([("20.00", 2)], False, "44.95", id="1-pedido-pequeno"),
    pytest.param([("20.00", 3)], False, "60.00", id="2-supera-el-umbral"),
    pytest.param([("55.00", 1)], True,  "54.45", id="3-socio-cae-bajo-el-umbral"),
    pytest.param([("25.00", 2)], False, "54.95", id="4-justo-50"),
    pytest.param([("3.33", 3)],  True,  "13.94", id="5-socio-con-centimos"),
]

CASOS_INVALIDOS = [
    pytest.param([],              id="6-pedido-vacio"),
    pytest.param([("20.00", -1)], id="7-cantidad-negativa"),
]


@pytest.mark.parametrize("lineas, es_socio, esperado", CASOS_VALIDOS)
def test_importe_final(lineas, es_socio, esperado):
    assert str(importe_final(lineas, es_socio)) == esperado


@pytest.mark.parametrize("lineas", CASOS_INVALIDOS)
def test_pedido_invalido(lineas):
    with pytest.raises(PedidoInvalido):
        importe_final(lineas)
