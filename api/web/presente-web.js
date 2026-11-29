// Sistema web do Presente ligado à API de verdade.
//
// A página é a das telas da colega do grupo (telas-presente/, sem alteração).
// Este arquivo roda DEPOIS dela e carrega, em ordem, as partes ligadas à API:
//
//   js/base.js           conversa com a API, dados guardados, casca da página
//   js/entrada.js        login, saída e menus dos três perfis
//   js/acoes-presenca.js justificar falta e alterar presença (com motivo)
//   js/relatorios.js     a grade de frequência (professor e secretaria)
//   js/professor.js      Início, Minhas turmas, Painel de chamada, Relatórios
//   js/secretaria.js     Painel, Usuários, Disciplinas, Turmas, Relatórios
//   js/biometria.js      Cadastro biométrico (leitor USB pelo Chrome)
//   js/aluno.js          Início, Minhas disciplinas, Histórico
import { iniciar } from './js/entrada.js';
import './js/acoes-presenca.js';
import './js/relatorios.js';
import './js/professor.js';
import './js/secretaria.js';
import './js/biometria.js';
import './js/aluno.js';

iniciar();
