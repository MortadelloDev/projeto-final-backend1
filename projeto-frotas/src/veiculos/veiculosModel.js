// [FLUXO] Base de dados em memória para Veículos da Suzantour
let veiculos = [
  { id: 1, placa: "SUZ-1020", modelo: "Marcopolo Paradiso G8", tipo: "rodoviario", status: "disponivel" },
  { id: 2, placa: "SUZ-3040", modelo: "Caio Apache Vip V", tipo: "urbano", status: "em_rota" },
  { id: 3, placa: "SUZ-5060", modelo: "Volare Attack 9", tipo: "fretamento", status: "disponivel" }
];

let proximoId = 4;

module.exports = {
  // [TRANSF] Retorna todos os veículos ou filtra por status/tipo
  listar: (filtros = {}) => {
    let resultado = veiculos;
    if (filtros.status) {
      resultado = resultado.filter(v => v.status.toLowerCase() === filtros.status.toLowerCase());
    }
    if (filtros.tipo) {
      resultado = resultado.filter(v => v.tipo.toLowerCase() === filtros.tipo.toLowerCase());
    }
    return resultado;
  },

  // [TRANSF] Busca veículo por ID
  buscarPorId: (id) => veiculos.find(v => v.id === parseInt(id)),

  // [TRANSF] Cria um novo veículo com o campo tipo
  criar: (dados) => {
    const novoVeiculo = {
      id: proximoId++,
      placa: dados.placa,
      modelo: dados.modelo,
      tipo: dados.tipo || "urbano",
      status: dados.status || "disponivel"
    };
    veiculos.push(novoVeiculo);
    return novoVeiculo;
  },

  // [TRANSF] Atualiza veículo existente
  atualizar: (id, dados) => {
    const index = veiculos.findIndex(v => v.id === parseInt(id));
    if (index === -1) return null;

    veiculos[index] = {
      ...veiculos[index],
      ...dados,
      id: parseInt(id)
    };
    return veiculos[index];
  },

  // [TRANSF] Remove veículo
  deletar: (id) => {
    const index = veiculos.findIndex(v => v.id === parseInt(id));
    if (index === -1) return false;
    veiculos.splice(index, 1);
    return true;
  }
};