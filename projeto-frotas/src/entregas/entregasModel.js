// [FLUXO] Base de dados em memória para Operações/Entregas da Suzantour
let entregas = [
  { id: 1, veiculoId: 2, enderecoDestino: "Terminal Santo André", status: "em_andamento", tipo: "linha_regular" },
  { id: 2, veiculoId: 1, enderecoDestino: "Rodoviária Tietê", status: "pendente", tipo: "rodoviario" },
  { id: 3, veiculoId: 3, enderecoDestino: "Polo Petroquímico Mauá", status: "concluida", tipo: "fretamento" }
];

let proximoId = 4;

module.exports = {
  // [TRANSF] Retorna todas as entregas com suporte a query params (status, veiculoId, tipo)
  listar: (filtros = {}) => {
    let resultado = entregas;
    if (filtros.status) {
      resultado = resultado.filter(e => e.status.toLowerCase() === filtros.status.toLowerCase());
    }
    if (filtros.veiculoId) {
      resultado = resultado.filter(e => e.veiculoId === parseInt(filtros.veiculoId));
    }
    if (filtros.tipo) {
      resultado = resultado.filter(e => e.tipo.toLowerCase() === filtros.tipo.toLowerCase());
    }
    return resultado;
  },

  // [TRANSF] Busca entrega por ID
  buscarPorId: (id) => entregas.find(e => e.id === parseInt(id)),

  // [TRANSF] Cria uma nova entrega com o campo tipo
  criar: (dados) => {
    const novaEntrega = {
      id: proximoId++,
      veiculoId: parseInt(dados.veiculoId),
      enderecoDestino: dados.enderecoDestino,
      status: dados.status || "pendente",
      tipo: dados.tipo || "fretamento"
    };
    entregas.push(novaEntrega);
    return novaEntrega;
  },

  // [TRANSF] Atualiza entrega existente
  atualizar: (id, dados) => {
    const index = entregas.findIndex(e => e.id === parseInt(id));
    if (index === -1) return null;

    entregas[index] = {
      ...entregas[index],
      ...dados,
      id: parseInt(id)
    };
    return entregas[index];
  },

  // [TRANSF] Deleta entrega
  deletar: (id) => {
    const index = entregas.findIndex(e => e.id === parseInt(id));
    if (index === -1) return false;
    entregas.splice(index, 1);
    return true;
  }
};