-- Add 15 topics that the NMC CBME 2024 syllabus has and the bank lacked
-- (syllabus match, 5 Dec 2026). All are Pro (not in free_modules) and start empty;
-- questions are added later. Existing topics keep their id, key and URL.

begin;

insert into public.modules (id, subject_id, module_key, name, section) values
  (833, 1000109, 'm59', 'Urogenital System', 'Embryology'),
  (834, 1000109, 'm60', 'Nervous Tissue and Endocrine Glands', 'Histology'),
  (835, 1000112, 'm67', 'Environmental and Nutritional Diseases', 'General Pathology'),
  (836, 1000112, 'm68', 'Large Intestine - Neoplastic Conditions', 'Gastrointestinal System'),
  (837, 1000112, 'm69', 'Adrenal Gland', 'Endocrine System and Breast'),
  (838, 1000114, 'm61', 'Pharmacodynamics and Adverse Drug Reactions', 'General Pharmacology'),
  (839, 1000114, 'm62', 'Insulin and Injectable Antidiabetics', 'Endocrine System'),
  (840, 1000114, 'm63', 'Drugs for Anaemia', 'Hematology'),
  (841, 1000114, 'm64', 'Cell Cycle Non-specific Cytotoxic Drugs', 'Anti-Neoplastic Agents'),
  (842, 1000114, 'm65', 'Immunosuppressants', 'Immunomodulators'),
  (843, 1000120, 'm60', 'Minimally Invasive Surgery', 'General Surgery'),
  (844, 1000120, 'm61', 'Lymphatics and Lymphoedema', 'Cardiothoracic & Vascular Surgery'),
  (845, 1000120, 'm62', 'Benign Skin and Subcutaneous Lesions', 'Skin'),
  (846, 1000155, 'm47', 'Other Medical Disorders in Pregnancy', 'Medical and Surgical Complications in Pregnancy'),
  (847, 1000141, 'm31', 'Poliomyelitis and Cerebral Palsy', 'Paediatric Orthopaedics');
select setval('public.modules_id_seq', (select max(id) from public.modules));

update public.subjects s set
  module_count = (select count(*) from public.modules m where m.subject_id = s.id);

commit;

-- UNDO (only while these topics hold no questions):
-- begin;
-- delete from public.modules where id between 833 and 847;
-- update public.subjects s set module_count = (select count(*) from public.modules m where m.subject_id = s.id);
-- commit;
