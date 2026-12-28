// Restrições: impedem nó duplicado se o script rodar de novo
CREATE CONSTRAINT usuario_nome IF NOT EXISTS FOR (u:Usuario) REQUIRE u.nome IS UNIQUE;
CREATE CONSTRAINT musica_titulo IF NOT EXISTS FOR (m:Musica) REQUIRE m.titulo IS UNIQUE;
CREATE CONSTRAINT artista_nome IF NOT EXISTS FOR (a:Artista) REQUIRE a.nome IS UNIQUE;
CREATE CONSTRAINT genero_nome IF NOT EXISTS FOR (g:Genero) REQUIRE g.nome IS UNIQUE;

// Músicas, artistas e gêneros (todos fictícios)
UNWIND [
  ['Primeira Viagem',  'Trio Itinerário',  'Samba'],
  ['Ponto Final',      'Trio Itinerário',  'Samba'],
  ['Roda na Praça',    'Lia Cardoso',      'Samba'],
  ['Asfalto Quente',   'MC Catraca',       'Rap'],
  ['Zona Sul',         'MC Catraca',       'Rap'],
  ['Rima de Busão',    'Coletivo 6x1',     'Rap'],
  ['Janela Aberta',    'Lia Cardoso',      'MPB'],
  ['Chuva na Marginal','Nina Prado',       'MPB'],
  ['Luz do Terminal',  'Nina Prado',       'MPB'],
  ['Deploy de Sexta',  'Banda Commit',     'Rock'],
  ['Erro 404',         'Banda Commit',     'Rock'],
  ['Garagem',          'Os Retrovisores',  'Rock']
] AS linha
MERGE (m:Musica {titulo: linha[0]})
MERGE (a:Artista {nome: linha[1]})
MERGE (g:Genero {nome: linha[2]})
MERGE (m)-[:DE]->(a)
MERGE (m)-[:DO_GENERO]->(g);

// O que cada pessoa ouviu: música, quantas vezes e em que período
UNWIND [
  ['Ana','Primeira Viagem',8,'manha'], ['Ana','Ponto Final',5,'manha'], ['Ana','Janela Aberta',3,'noite'],
  ['Bruno','Primeira Viagem',6,'manha'], ['Bruno','Ponto Final',4,'tarde'], ['Bruno','Roda na Praça',7,'manha'], ['Bruno','Chuva na Marginal',2,'noite'],
  ['Carla','Janela Aberta',9,'noite'], ['Carla','Chuva na Marginal',6,'noite'], ['Carla','Luz do Terminal',5,'noite'], ['Carla','Primeira Viagem',1,'tarde'],
  ['Diego','Asfalto Quente',10,'tarde'], ['Diego','Zona Sul',7,'tarde'], ['Diego','Deploy de Sexta',2,'noite'],
  ['Elisa','Deploy de Sexta',8,'tarde'], ['Elisa','Erro 404',6,'tarde'], ['Elisa','Garagem',4,'noite'], ['Elisa','Asfalto Quente',3,'tarde'],
  ['Fabio','Zona Sul',5,'manha'], ['Fabio','Rima de Busão',9,'manha'], ['Fabio','Asfalto Quente',4,'tarde']
] AS linha
MERGE (u:Usuario {nome: linha[0]})
WITH u, linha
MATCH (m:Musica {titulo: linha[1]})
MERGE (u)-[o:OUVIU]->(m)
SET o.vezes = linha[2], o.periodo = linha[3];

// Curtidas
UNWIND [
  ['Ana','Primeira Viagem'], ['Bruno','Primeira Viagem'], ['Bruno','Roda na Praça'],
  ['Carla','Janela Aberta'], ['Carla','Luz do Terminal'], ['Diego','Asfalto Quente'],
  ['Elisa','Erro 404'], ['Fabio','Rima de Busão']
] AS linha
MATCH (u:Usuario {nome: linha[0]}), (m:Musica {titulo: linha[1]})
MERGE (u)-[:CURTIU]->(m);

// Artistas seguidos
UNWIND [
  ['Ana','Lia Cardoso'], ['Bruno','Trio Itinerário'], ['Carla','Nina Prado'],
  ['Diego','MC Catraca'], ['Elisa','Banda Commit'], ['Fabio','Coletivo 6x1']
] AS linha
MATCH (u:Usuario {nome: linha[0]}), (a:Artista {nome: linha[1]})
MERGE (u)-[:SEGUE]->(a);
