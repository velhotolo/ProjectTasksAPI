<div align="center">

# ⚡ EZERGONAL TASK & PROJECT FORGE ⚡
### *A API Minimalista Forjada nas Banhas Translúcidas do Reino de Shakironil*

[![Lua Version](https://img.shields.io/badge/Lua-5.1%20%7C%205.2%20%7C%20LuaJIT-000080?style=for-the-badge&logo=lua&logoColor=white)](https://www.lua.org)
[![Engine](https://img.shields.io/badge/Server-Pegasus.lua-blueviolet?style=for-the-badge)](https://github.com/EvandroLG/pegasus.lua)
[![Database](https://img.shields.io/badge/Database-SQLite3-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://www.sqlite.org)
[![Approval](https://img.shields.io/badge/Chancela-Rufat%20Mamadli-gold?style=for-the-badge)](https://github.com)
[![Status](https://img.shields.io/badge/Performance-Banha%20Pura%20Sem%20Bloat-brightgreen?style=for-the-badge)](https://github.com)

<p align="center">
  <b>Uma arquitetura REST brutalista e implacável para gerenciamento de projetos e tarefas, imune ao bloatware moderno e abençoada pelo sumo clero de Ezergon.</b>
</p>

---

</div>

## 📜 Manifesto Bogado

Cansado de servidores web que devoram 4 gigabytes de RAM antes de entregar um `Hello World`? O **Ezergonal Task Forge** rejeita o frameworkismo decadente e abraça a pureza do aço de Lua acoplado ao motor HTTP **Pegasus** e ao armazenamento atômico do **SQLite3**.

Aqui não existem camadas desnecessárias de abstração:
- **Foreign Keys Reais:** Se um Projeto for executado pela foice do `DELETE`, todas as suas tarefas sucumbem em cascata (`CASCADE`) pelas leis do abismo.
- **Validação Cronológica Rígida:** O formato `YYYY-MM-DD` é imposto com checagens numéricas de calendário.
- **Teto Anti-Sobrecarga:** Proteção contra buffers mastodônticos com corte sumário em `8 KB` por requisição (HTTP 413).

---

## 🛠️ Pré-Requisitos e Dependências

Para erguer o monolito, certifique-se de possuir o interpretador Lua e os módulos Luarocks instalados:

```bash
# Instalação das bibliotecas via LuaRocks
luarocks install pegasus
luarocks install dkjson
luarocks install lsqlite3
```

---

## 🚀 Como Inicializar

Execute o servidor a partir do diretório raiz:

```bash
lua desktop.lua
```

O servidor escutará requisições na porta **3000**:
```text
http://127.0.0.1:3000
```

---

## 📍 Mapa de Rotas e Endpoints

### 📁 1. Módulo de Projetos (`/projects`)

| Método | Rota | Descrição | Status Sucesso |
| :---: | :--- | :--- | :---: |
| `GET` | `/projects` | Lista todos os projetos cadastrados | `200 OK` |
| `GET` | `/projects/:id` | Busca projeto por ID (inclui lista de tarefas filhas) | `200 OK` |
| `POST` | `/projects` | Cria um novo projeto | `201 Created` |
| `DELETE` | `/projects/:id` | Deleta o projeto e cascadeia a destruição das tarefas | `200 OK` |

---

### 📋 2. Módulo de Tarefas (`/tasks`)

| Método | Rota | Descrição | Status Sucesso |
| :---: | :--- | :--- | :---: |
| `GET` | `/projects/:id/tasks` | Lista todas as tarefas vinculadas a um projeto | `200 OK` |
| `POST` | `/projects/:id/tasks` | Registra uma nova tarefa associada ao projeto | `201 Created` |
| `GET` | `/tasks/:id` | Busca uma tarefa isolada por seu ID | `200 OK` |
| `DELETE` | `/tasks/:id` | Exclui sumariamente uma tarefa | `200 OK` |

---

## 🧪 Bateria de Testes Rápidos (`cURL`)

Copie e cole no terminal para testar todo o ecossistema:

### 1. Criar um Projeto Novo
```bash
curl -X POST http://127.0.0.1:3000/projects \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Expedição ao Covil de Rufat Mamadli",
    "tags": "rpg,abismo,boss"
  }'
```

### 2. Listar Todos os Projetos
```bash
curl -X GET http://127.0.0.1:3000/projects
```

### 3. Consultar Projeto Específico (com tarefas aninhadas)
```bash
curl -X GET http://127.0.0.1:3000/projects/1
```

### 4. Criar uma Tarefa Vinculada ao Projeto 1
```bash
curl -X POST http://127.0.0.1:3000/projects/1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Afiar a Lâmina de Podanza",
    "tag": "equipamento",
    "deadline": "2026-12-31"
  }'
```

### 5. Listar Apenas as Tarefas do Projeto 1
```bash
curl -X GET http://127.0.0.1:3000/projects/1/tasks
```

### 6. Buscar Tarefa por ID
```bash
curl -X GET http://127.0.0.1:3000/tasks/1
```

### 7. Deletar Tarefa
```bash
curl -X DELETE http://127.0.0.1:3000/tasks/1
```

### 8. Deletar Projeto (Testando Remoção em Cascata)
```bash
curl -X DELETE http://127.0.0.1:3000/projects/1
```

---

## ⚠️ Nota

No futuro fazer uma Dashboard TRANSADA em Lua and LÖVE. ALOTTA of LÖVE.
