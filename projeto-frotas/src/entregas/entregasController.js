const express = require('express');
const router = express.Router();
const EntregasModel = require('./entregasModel');

// [FLUXO] GET /entregas - Lista entregas (suporta ?status=, ?veiculoId= e ?tipo=)
router.get('/', (req, res) => {
  const resultado = EntregasModel.listar(req.query);
  res.status(200).json(resultado);
});

// [FLUXO] GET /entregas/:id - Busca entrega por ID
router.get('/:id', (req, res) => {
  const entrega = EntregasModel.buscarPorId(req.params.id);
  // [ERRO] Entrega não encontrada
  if (!entrega) {
    return res.status(404).json({ erro: "Entrega não encontrada" });
  }
  res.status(200).json(entrega);
});

// [FLUXO] POST /entregas - Cria uma nova entrega
router.post('/', (req, res) => {
  const { veiculoId, enderecoDestino } = req.body;
  // [ERRO] Validação de campos obrigatórios
  if (!veiculoId || !enderecoDestino) {
    return res.status(400).json({ erro: "Campos 'veiculoId' e 'enderecoDestino' são obrigatórios" });
  }
  const novaEntrega = EntregasModel.criar(req.body);
  res.status(201).json(novaEntrega);
});

// [FLUXO] PUT /entregas/:id - Atualiza entrega
router.put('/:id', (req, res) => {
  const entregaAtualizada = EntregasModel.atualizar(req.params.id, req.body);
  // [ERRO] Entrega não encontrada para atualização
  if (!entregaAtualizada) {
    return res.status(404).json({ erro: "Entrega não encontrada" });
  }
  res.status(200).json(entregaAtualizada);
});

// [FLUXO] DELETE /entregas/:id - Remove entrega
router.delete('/:id', (req, res) => {
  const deletado = EntregasModel.deletar(req.params.id);
  // [ERRO] Entrega não encontrada para exclusão
  if (!deletado) {
    return res.status(404).json({ erro: "Entrega não encontrada" });
  }
  res.status(204).send();
});

// [FLUXO] Exporta o roteador
module.exports = router;