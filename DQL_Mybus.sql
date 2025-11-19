-- Q1: Prenotazioni con biglietti e tratte
SELECT
    p.id AS num_prenotazione, p.data_prenotazione, p.stato_prenotazione, p.canale_vendita
    , ps.nome AS intestatario_nome, ps.cognome AS intestatario_cognome
    , b.id AS num_biglietto, b.data_viaggio, b.prezzo, b.stato AS stato_biglietto
    , t.origine, t.destinazione
FROM prenotazioni p 
JOIN passeggeri ps ON ps.id = p.id_passeggero_intestatario
JOIN biglietti b ON b.id_prenotazione = p.id
JOIN tratte t ON t.id = b.id_tratta
ORDER BY p.id, b.id desc;

-- Q2: Viaggi pianificati in stato valido con mezzo e conducente 
SELECT
    v.id AS id_viaggio,  v.data_partenza
    , t.origine, t.destinazione
    , m.targa AS targa_mezzo, m.tipologia AS tipologia_mezzo
    , c.nome AS conducente_nome, c.cognome AS conducente_cognome
FROM viaggi v
JOIN tratte t ON t.id = v.id_tratta
JOIN mezzi m  ON m.id = v.id_mezzo
JOIN conducenti c ON c.id = v.id_conducente
WHERE esito is true
ORDER BY v.data_partenza;

-- Q3: Tutte le combinazioni di tratte con cambio tra origine e destinazione
SELECT
	t1.origine AS origine, t1.destinazione  AS scalo
	, t2.destinazione AS destinazione_finale
    , c.localita AS localita_cambio, c.tempo_attesa
FROM tratte t1
JOIN cambi c ON c.id_tratta_partenza = t1.id
JOIN tratte t2 ON c.id_tratta_arrivo = t2.id;

-- Q4: Totale importi per stato di pagamento
SELECT
	stato_pagamento, COUNT(*) AS numero_pagamenti, SUM(importo) AS totale_importo
FROM pagamenti
GROUP BY stato_pagamento
ORDER BY stato_pagamento;

-- Q5: Prenotazioni che coinvolgono più passeggeri
SELECT
    p.id AS id_prenotazione, p.data_prenotazione, p.stato_prenotazione
    , COUNT(DISTINCT b.id_passeggero) AS numero_passeggeri
    , STRING_AGG(DISTINCT ps.nome || ' ' || ps.cognome, ', ') AS passeggeri_coinvolti
FROM prenotazioni p
JOIN biglietti b ON b.id_prenotazione = p.id
JOIN passeggeri ps ON ps.id = b.id_passeggero
GROUP BY p.id, p.data_prenotazione, p.stato_prenotazione
HAVING COUNT(DISTINCT b.id_passeggero) > 1
ORDER BY p.id;

-- F1: Verifica della validità biglietto per presunti utilizzi applicativi
SELECT verifica_biglietto_valido(3);