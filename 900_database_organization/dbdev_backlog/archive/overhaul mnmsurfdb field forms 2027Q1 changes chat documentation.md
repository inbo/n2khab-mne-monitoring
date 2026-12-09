---
tags:
  - chat
  - mnmsurfdb
  - NDT
  - FM
started: 2026-11-30
finished: 2026-12-01
execution:
  - FM
  - NDT
status: true
---

## Observations - Or Not?

- #FM
> Hierover nog een vraagje: alles wat tot nu toe bij "poel" / "plas" in de tab
> te zien was, kon optioneel aangezet worden. Maar heb ik het goed begrepen dat
> die velden die daarvan over blijven nu altijd verplicht zijn? (Dus, vooral
> vegetatiebeschrijving op plasniveau in de zomer; maar ook shading/coverage via
> de foto?)
>
> Ik vraag ook omdat ik de reeds ingevulde data dan na een nieuwe structuur ga
> verplaatsen, en wat opruimen (percentage -> klasse).
>
> Voor "verstoringen" is het duidelijk, daar blijft de optionele ontkoppeling
> van de DATACOLL-activiteiten (jullie kunnen dus overal op de kaart bijkomende
> verstoringen noteren).  Voor "weersomstandigheden" ben ik geneigt om die als
> bijkomend/mogelijks ontkoppelt te houden: moesten ze bv. meerdere plassen
> dichtbij elkaar bemonsteren, dan voldoet het als ze het 1 keer aanvullen. Wij
> linken dit later via bezoeksdatum en ruimtelijke afstand.

- #NDT
> Goede opmerkingen! Ik denk er even verder over na...

- #FM
> Ik denk dat we de tab "plas" best als een aparte tabel houden ("Observation"),
> voor de mogelijkheid om tijdens de vegetatieperiode gemakkelijker extra
> bezoeken in te plannen. Zo kunnen we bv. in een plas die van een winter-panel
> is wel in de winter zonder vegetatieopname en alles vlot bemonsteren, en in de
> zomer nog eens terug komen om de plas beter te characteriseren.  (De
> zomervegetatie heeft dan wel vermoed ik geen invloed op de winter-stikstof,
> maar wie weet, is het goed om de steekproefeenheid beter te beschrijven.)

- #NDT
> Het zou inderdaad de bedoeling zijn dat vegetatiebeschrijving en coverage
> tweemaandelijks in de lente-zomerperiode worden opgenomen, dus verplichte
> velden.

- #NDT
> "Verstoringen": Ik zou hierin wel willen vermijden dat ze denken dat dit
> optioneel in te vullen is, terwijl ze toch bij elk bezoek attent moeten zijn
> voor eventuele verstoringen. Het kunnen aanduiden op de kaart is daarentegen
> puur optioneel. Door volledig te ontkoppelen, zal het dan duidelijk genoeg zijn
> dat ze toch telkens de checklist moeten bekijken? 
> 
> "weer": goede redenering, alleen vind ik het wat tricky als het weer plots
> omslaat. Gedurende de dag kan er toch wel wat verandering zijn. Regen bij de ene
> en stralend weer bij de andere, die maar een paar uur na elkaar bemonsterd zijn.
> Ik zou ervoor toch opteren dit telkens te noteren bij elke poel.


- #FM
> "verstoringen": dit kan in een aparte tabblad (altijd zichtbaar), dan is het
> nog prominenter en duidelijker; en zodra ze het vinkje zetten verschijnen de
> extra velden.
> 
> Voor "weer" is uiteraard ook altijd de optie om het bij verandering een tweede
> keer in te geven. Maar dit kan even wel zijn eigen tabblad krijgen.



## Vegetatietabel

- #FM
> Nog een andere punt in de "veldformulier 2027" waar ik niet voldoende genoteerd
> heb: tot nu toe hebben we enkel een vinkje voor "aanwezigheid
> vegetatie/metaphyton/drijflaag" op het staalnamepunt, toelichting indien "ja".
>
> Maar ipv de toelichting komt nu wel een kopie van de inhoud van tabel
> "bedekking/PVI/drijvend/emergent/metaphyton". In die tabel zitten dus ook
> "drijvend"e aan te duiden.  Moeten jullie dan nog een extra veld hebben voor
> "aanwezigheid drijflaag"? (Die was er ooit, nooit echt gebruikt, en normaal zou
> ik dat veldje nu mee verwijderen.)
>
> Of is "drijflaag" dan altijd duidelijk "aanwezig" als we ">1" bij de klasses van
> "pleustophyten" en "nymphaeiden" aanduiden? dan is het extra veld overbodig.

- #NDT
> Inderdaad, best veldje met aanwezigheid veg/mf `[metafyton]` en indien
> aanwezig specificeren in 2m radius rond staalnamepunt welke vegetatie (%) er
> aanwezig is, i.e.  %submers, %emergent, %metaphyten, %floating (met
> nymphaeiden en pleustofyten), %openwater (of bedekking). Drijflaag valt hier
> niet onder, dus dit dan best apart. Ook apart veldje voor ijslaag.

## Klasse *versus* Percentage

- #FM
> En nog eentje: ik ga nu definitief dropdowns voor de "Klasse" bij de
> vegetatietabel toevoegen. Alle kolomnen hebben dezelfde klasse; maar ik bouw
> het ineens zo dat we dit desnoods ook ooit kunnen ontkoppelen. De collega's
> zien in de dropdowns dan de klasse en ook percentage-bereik.
>
> Maar: ik heb nu al het probleem dat de verschillende collega's dit anders
> geinterpreteerd hebben (Wim en Lise met percentages).  Ik ga dit nu een keer
> oplossen door alle percentages op klasse overtezetten. Maar: wij kunnen dan
> niet meer terug. Klasse naar een waarde vertalen is niet mogelijk.
> Bijvoorbeeld kunnen de "25%" datapunten van Lise en Wim in twee klassen
> terecht komen; en voor die twee weet ik dan nog dat ze aan de onderkant van
> klasse 3 zitten - maar die informatie is intransparant.
>
> Ik blijf een fan van continue waardes voor die velden: de onzekerheid van de
> persoonlijke inschatting is voor de analyse later beter the interpreteren dan
> de klassen.
>
> Mini-intuitieverwarring: "Klasse 1" zou ook "Klasse 0" kunnen zijn omdat ze
> overeen komt met "0%". Maar maakt niet uit. Voor het moment hou ik de klassen
> exact zo als in de tabel aangegeven.

- #NDT
> Ik volg je redenering hierin en ik deel ook je mening om eerder continue
> waarden te noteren. Ik denk dat wij bij onze data-analyse wel met klassen
> zullen werken, maar misschien is het beter dat wij dit doen en niet de
> veldmedewerkers. Voor mij oké om het dan toch op percentages te houden, Falk.

- #FM
> Oké, prima, dan ga ik dit weer overschakelen naar percentages. Normaal zit er
> ook een "slider"-widget in QGIS, ik ga nog eens proberen of we dit naar QField
> krijgen.
