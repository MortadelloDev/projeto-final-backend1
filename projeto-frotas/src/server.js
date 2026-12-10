const express = require('express');
const path = require('path');
const app = express();
const PORT = 3030;

// [TRANSF] Middleware para interpretar JSON no corpo das requisições
app.use(express.json());

// [FLUXO] Serve a interface web estática na raiz (http://localhost:3030)
app.use(express.static(path.join(__dirname, '../public')));

// [FLUXO] Importação das Rotas e Models
const veiculosRoutes = require('./veiculos/veiculosController');
const entregasRoutes = require('./entregas/entregasController');
const VeiculosModel = require('./veiculos/veiculosModel');
const EntregasModel = require('./entregas/entregasModel');

// [TRANSF] Registro das Rotas
app.use('/veiculos', veiculosRoutes);
app.use('/entregas', entregasRoutes);

// [FLUXO] Endpoint Analítico /api/v1/dashboard
app.get('/api/v1/dashboard', (req, res) => {
  try {
    // [TRANSF] Consolida métricas de veículos e entregas
    const veiculos = VeiculosModel.listar();
    const entregas = EntregasModel.listar({});

    res.status(200).json({
      resumo_frota: {
        total_veiculos: veiculos.length,
        disponiveis: veiculos.filter(v => v.status === 'disponivel').length,
        em_rota: veiculos.filter(v => v.status === 'em_rota').length
      },
      resumo_entregas: {
        total_entregas: entregas.length,
        pendentes: entregas.filter(e => e.status === 'pendente').length,
        em_andamento: entregas.filter(e => e.status === 'em_andamento').length,
        concluidas: entregas.filter(e => e.status === 'concluida').length
      }
    });
  } catch (error) {
    // [ERRO] Falha ao processar métricas do dashboard
    res.status(500).json({ erro: 'Falha ao gerar dados do dashboard' });
  }
});

// [FLUXO] Servidor escutando na porta configurada (aceita localhost e rede local)
app.listen(PORT, '0.0.0.0', () => {
  console.log(`[Debian Linux] Servidor Suzantour rodando na porta ${PORT}`);
  console.log(`Painel Web: http://localhost:${PORT}`);
  console.log(`Processo PID: ${process.pid}`);
});