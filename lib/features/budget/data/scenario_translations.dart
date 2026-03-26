/// Client-side translation map for budget scenario fields stored in Italian in the DB.
/// When locale is 'it', returns the original value. When 'en', returns the translated value.
class ScenarioTranslations {
  ScenarioTranslations._();

  /// Translate the scenario name.
  static String name(String original, String locale) {
    if (locale == 'it') return original;
    return _names[original] ?? original;
  }

  /// Translate the scenario description.
  static String description(String original, String locale) {
    if (original.isEmpty || locale == 'it') return original;
    return _descriptions[original] ?? original;
  }

  static const _names = <String, String>{
    'Piano Base': 'Base Plan',
    'D1 — Espansione Commerciale': 'D1 — Commercial Expansion',
    'D2 — Dev Scale-up': 'D2 — Dev Scale-up',
    'D3 — Operations & Logistica': 'D3 — Operations & Logistics',
    'D4 — Marketing & Brand': 'D4 — Marketing & Brand',
    'D5 — Espansione EU': 'D5 — EU Expansion',
  };

  static const _descriptions = <String, String>{
    // Piano Base
    'Team snello: 2 sviluppatori in outsourcing, CTO interno, founder operativo, 1 commerciale dal mese 3. Marketing a 7K/mese per acquisizione B2B e D2C. OPEX medio 28.800/mese. Breakeven al mese 11. Target mese 18: 4.574 abbonati (2.763 B2B + 1.811 D2C), MRR 129K. Cassa minima 217K al mese 10, cassa finale 425K. Seed-ready.':
        'Lean team: 2 outsourced developers, in-house CTO, hands-on founder, 1 sales rep from month 3. Marketing at 7K/month for B2B and D2C acquisition. Average OPEX 28,800/month. Breakeven at month 11. Month 18 target: 4,574 subscribers (2,763 B2B + 1,811 D2C), MRR 129K. Minimum cash 217K at month 10, final cash 425K. Seed-ready.',

    // D1
    'Costruire una macchina commerciale autonoma che chiude contratti corporate senza dipendere dal founder. Team commerciale scaglionato: si parte con un commerciale Italia dedicato alle PMI, poi si aggiunge un commerciale EU per il DACH e mercati europei, infine un sales manager che coordina il team e gestisce i clienti piu grandi. In parallelo, marketing aggressivo dal primo mese per accelerare il canale D2C e generare brand awareness prima che i ricavi compensino i costi.':
        'Build an autonomous sales machine that closes corporate contracts without depending on the founder. Staggered sales team: start with one Italy-focused sales rep for SMEs, then add an EU sales rep for DACH and European markets, finally a sales manager to coordinate the team and handle larger clients. In parallel, aggressive marketing from month one to accelerate the D2C channel and generate brand awareness before revenue offsets costs.',

    // D2
    'Accelerare la roadmap prodotto e trasformare il MVP in piattaforma scalabile. Terzo sviluppatore per velocizzare lo sviluppo, UX designer dedicato per alzare la qualita dell\'esperienza utente, e marketing boost per spingere l\'adozione. Obiettivi: app nativa iOS e Android per alzare la retention, API per integrazione con piattaforme welfare europee come Edenred, e dashboard ESG avanzata per i clienti corporate. Investimento a lungo termine: i costi partono subito ma i ricavi arrivano solo quando il prodotto e pronto.':
        'Accelerate the product roadmap and transform the MVP into a scalable platform. Third developer to speed up development, dedicated UX designer to raise the quality of the user experience, and marketing boost to drive adoption. Goals: native iOS and Android app to raise retention, API for integration with European welfare platforms like Edenred, and advanced ESG dashboard for corporate clients. Long-term investment: costs start immediately but revenue only comes when the product is ready.',

    // D3
    'Hub logistico dedicato in Campania vicino ai fornitori per centralizzare packaging, stoccaggio e spedizioni. Partnership con corrieri a volume per sconti significativi. Setup cold chain per spedizioni di prodotto fresco refrigerato. Automazione del flusso ordini dal momento dell\'acquisto alla spedizione. Warehouse manager dedicato e packaging premium co-branded. L\'obiettivo e abbattere il costo spedizione per cliente, garantire la qualita del fresco, e reggere volumi da 3.000+ clienti senza colli di bottiglia logistici.':
        'Dedicated logistics hub in Campania near suppliers to centralize packaging, storage, and shipping. Partnership with volume carriers for significant discounts. Cold chain setup for refrigerated fresh product shipments. Order flow automation from purchase to shipping. Dedicated warehouse manager and premium co-branded packaging. The goal is to reduce shipping cost per customer, guarantee fresh produce quality, and handle 3,000+ customer volumes without logistics bottlenecks.',

    // D4
    'Campagna video professionale con produzione in campo: il contadino che coltiva, il raccolto, la trasformazione, l\'unboxing a casa del cliente. Tre produzioni in 18 mesi per coprire le stagioni. Contratti con influencer top tier da 500K-1M+ follower — non singoli post ma collaborazioni di 3-6 mesi con contenuti ricorrenti. Partecipazione a tre fiere food-tech internazionali (Anuga Colonia, SIAL Parigi, Cibus Parma) con stand e materiali. PR agency dedicata per placement su media food, sostenibilita e lifestyle. Budget ads aggiuntivo su Google e Meta per spingere il D2C con campagne strutturate e retargeting. Obiettivo: D2C da 1.811 a 4.000+ clienti al M18 e costruire un brand riconoscibile a livello nazionale e EU che alza la valutazione al seed round. €200K.':
        'Professional video campaign with in-field production: the farmer cultivating, the harvest, processing, the unboxing at the customer\'s home. Three productions over 18 months to cover the seasons. Contracts with top-tier influencers with 500K-1M+ followers — not single posts but 3-6 month collaborations with recurring content. Participation in three international food-tech fairs (Anuga Cologne, SIAL Paris, Cibus Parma) with booth and materials. Dedicated PR agency for placement in food, sustainability, and lifestyle media. Additional ads budget on Google and Meta to push D2C with structured campaigns and retargeting. Goal: D2C from 1,811 to 4,000+ customers by M18 and build a nationally and EU-recognized brand that raises the seed round valuation. €200K.',

    // D5
    'Localizzazione completa della piattaforma per tre mercati prioritari: Germania, Francia e Regno Unito. Pagamenti locali, valute, termini legali per paese, compliance etichettatura alimentare e fitosanitaria per spedizioni cross-border. Country manager part-time per il DACH. Outreach sui ESG manager europei. Partnership con piattaforme welfare locali per distribuzione. Setup logistico per spedizioni internazionali.':
        'Full platform localization for three priority markets: Germany, France, and the United Kingdom. Local payments, currencies, legal terms per country, food labeling and phytosanitary compliance for cross-border shipments. Part-time country manager for DACH. Outreach to European ESG managers. Partnership with local welfare platforms for distribution. Logistics setup for international shipments.',
  };
}
