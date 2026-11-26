const express = require('express');
const app = express();
const PORT = 3030;

// [TRANSF] Middleware para interpretar JSON no corpo das requisições
app.use(express.json());

// [FLUXO] Importação das Rotas
const veiculosRoutes = require('./veiculos/veiculosController'); 
const entregasRoutes = require('./entregas/entregasController');

// [TRANSF] Registro das Rotas
app.use('/veiculos', veiculosRoutes);
app.use('/entregas', entregasRoutes);

// [FLUXO] Servidor escutando na porta configurada-
app.listen(PORT, () => {
  console.log(`[Debian Linux] Servidor rodando na porta ${PORT}`);
  console.log(`Processo PID: ${process.pid}`);
});