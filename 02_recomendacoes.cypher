// Rode uma consulta por vez. Troque o nome em {nome: 'Ana'} para testar outra pessoa.

// 1. Quem ouve o que eu ouço também ouviu...
MATCH (eu:Usuario {nome: 'Ana'})-[:OUVIU]->(comum:Musica)<-[:OUVIU]-(outro:Usuario)
WITH eu, outro, count(comum) AS afinidade
MATCH (outro)-[:OUVIU]->(nova:Musica)
WHERE NOT (eu)-[:OUVIU]->(nova)
RETURN nova.titulo AS musica, sum(afinidade) AS pontos, collect(outro.nome) AS por_causa_de
ORDER BY pontos DESC, musica;

// 2. Mais músicas dos gêneros que eu mais toco
MATCH (eu:Usuario {nome: 'Ana'})-[o:OUVIU]->(:Musica)-[:DO_GENERO]->(g:Genero)
WITH eu, g, sum(o.vezes) AS plays
MATCH (nova:Musica)-[:DO_GENERO]->(g)
WHERE NOT (eu)-[:OUVIU]->(nova)
RETURN nova.titulo AS musica, g.nome AS genero, plays AS pontos
ORDER BY pontos DESC, musica;

// 3. Músicas dos artistas que eu sigo e ainda não ouvi
MATCH (eu:Usuario {nome: 'Ana'})-[:SEGUE]->(a:Artista)<-[:DE]-(nova:Musica)
WHERE NOT (eu)-[:OUVIU]->(nova)
RETURN nova.titulo AS musica, a.nome AS artista
ORDER BY musica;

// 4. O que toca nesse horário entre pessoas parecidas comigo
MATCH (eu:Usuario {nome: 'Ana'})-[:OUVIU]->(:Musica)<-[:OUVIU]-(outro:Usuario)
WITH DISTINCT eu, outro
MATCH (outro)-[o:OUVIU {periodo: 'manha'}]->(nova:Musica)
WHERE NOT (eu)-[:OUVIU]->(nova)
RETURN nova.titulo AS musica, sum(o.vezes) AS plays_de_manha
ORDER BY plays_de_manha DESC, musica;

// 5. Ranking misto: vizinhos (peso 3), gênero (peso 1) e artista seguido (peso 5)
MATCH (eu:Usuario {nome: 'Ana'})
MATCH (nova:Musica)
WHERE NOT (eu)-[:OUVIU]->(nova)
WITH eu, nova,
  COUNT { (eu)-[:OUVIU]->(:Musica)<-[:OUVIU]-(:Usuario)-[:OUVIU]->(nova) } AS vizinhos,
  COUNT { (eu)-[:OUVIU]->(:Musica)-[:DO_GENERO]->(:Genero)<-[:DO_GENERO]-(nova) } AS genero,
  COUNT { (eu)-[:SEGUE]->(:Artista)<-[:DE]-(nova) } AS segue
WITH nova, vizinhos * 3 + genero + segue * 5 AS pontos
WHERE pontos > 0
RETURN nova.titulo AS musica, pontos
ORDER BY pontos DESC, musica
LIMIT 5;

// 6. Usuário novo, sem histórico: as mais tocadas
MATCH (:Usuario)-[o:OUVIU]->(m:Musica)
RETURN m.titulo AS musica, sum(o.vezes) AS plays
ORDER BY plays DESC, musica
LIMIT 5;
