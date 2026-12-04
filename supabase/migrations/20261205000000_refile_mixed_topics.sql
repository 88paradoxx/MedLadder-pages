-- Re-file the questions that sat in "Mixed / Miscellaneous" topics.
-- Every question was read and given a proposed topic in review.refile
-- (question_id, from_module, to_module | new_topic, to_subject). This migration:
--   1. adds 92 new topics (all Pro: they are not added to free_modules),
--   2. moves each question to its proposed topic,
--   3. refreshes each subject's topic count.
-- Existing topics keep their id, key and URL. Questions with no better home stay
-- in their Mixed topic. To undo, run the block at the end.

begin;

insert into public.modules (id, subject_id, module_key, name, section) values
  (741, 1000119, 'm69', 'Resuscitation and Critical Care', 'General Medicine'),
  (742, 1000119, 'm70', 'Poisoning and Environmental Emergencies', 'General Medicine'),
  (743, 1000119, 'm71', 'Fluid and Electrolyte Disorders', 'Fluid and Electrolyte Disorders'),
  (744, 1000119, 'm72', 'Adrenal Disorders', 'Endocrine System'),
  (745, 1000119, 'm73', 'Nutrition, Obesity and Lipid Disorders', 'Endocrine System'),
  (746, 1000119, 'm74', 'Upper GI, Pancreas and Colon', 'Gastrointestinal System'),
  (747, 1000119, 'm75', 'Systemic Lupus Erythematosus', 'Rheumatological and Vascular Disorders'),
  (748, 1000119, 'm76', 'Gout, Spondyloarthritis and Other Arthritis', 'Rheumatological and Vascular Disorders'),
  (749, 1000119, 'm77', 'Tuberculosis', 'Respiratory System'),
  (750, 1000119, 'm78', 'Pleural and Mediastinal Diseases', 'Respiratory System'),
  (751, 1000119, 'm79', 'Glomerular Diseases', 'Renal System'),
  (752, 1000119, 'm80', 'Hypertension and Aortic Disease', 'Cardiovascular System'),
  (753, 1000119, 'm81', 'Anaemias and Red Cell Disorders', 'Haematology and Oncology'),
  (754, 1000119, 'm82', 'Bleeding, Clotting and Transfusion', 'Haematology and Oncology'),
  (755, 1000119, 'm83', 'Acute Leukaemias, Lymphomas and Myeloproliferative Disorders', 'Haematology and Oncology'),
  (756, 1000119, 'm84', 'Oncology and Paraneoplastic Syndromes', 'Haematology and Oncology'),
  (757, 1000119, 'm85', 'Infectious Diseases', 'Infectious Diseases'),
  (758, 1000185, 'm31', 'Staphylococcus and Micrococcus', 'Bacteriology'),
  (759, 1000185, 'm32', 'Herpesviruses', 'Virology'),
  (760, 1000185, 'm33', 'Poxviruses, Papillomaviruses, Polyomaviruses and Parvoviruses', 'Virology'),
  (761, 1000185, 'm34', 'Respiratory Viruses - Orthomyxo, Paramyxo and Adenoviruses', 'Virology'),
  (762, 1000185, 'm35', 'Rabies', 'Virology'),
  (763, 1000185, 'm36', 'HIV and Other Retroviruses', 'Virology'),
  (764, 1000120, 'm51', 'Perioperative Care', 'General Surgery'),
  (765, 1000120, 'm52', 'Surgical Infections', 'General Surgery'),
  (766, 1000120, 'm53', 'Principles of Surgical Oncology', 'General Surgery'),
  (767, 1000120, 'm54', 'Transplantation', 'General Surgery'),
  (768, 1000120, 'm55', 'Adrenal and Parathyroid Surgery', 'Endocrine System'),
  (769, 1000120, 'm56', 'Peritoneum and Retroperitoneum', 'Lower GI & Hernia Surgery'),
  (770, 1000120, 'm57', 'Neurosurgery - Brain Tumours, Hydrocephalus and Vascular Lesions', 'Neurosurgery'),
  (771, 1000120, 'm58', 'Cardiac Surgery', 'Cardiothoracic & Vascular Surgery'),
  (772, 1000120, 'm59', 'Thoracic Surgery and Mediastinum', 'Cardiothoracic & Vascular Surgery'),
  (773, 1000122, 'm34', 'Paediatric Emergencies, Resuscitation and Poisoning', 'Paediatric Emergencies'),
  (774, 1000122, 'm35', 'Genetic Syndromes and Skeletal Dysplasias', 'Genetic Disorders'),
  (775, 1000122, 'm36', 'Immunisation', 'Childhood Infections'),
  (776, 1000122, 'm37', 'Primary Immunodeficiency Disorders', 'Childhood Infections'),
  (777, 1000122, 'm38', 'Acquired Heart Disease and Arrhythmias in Children', 'Cardiovascular System'),
  (778, 1000122, 'm39', 'Seizures and Epilepsy in Children', 'Paediatric Neurology'),
  (779, 1000122, 'm40', 'Hydrocephalus, CNS Malformations and Cerebral Palsy', 'Paediatric Neurology'),
  (780, 1000122, 'm41', 'Neurocutaneous Syndromes', 'Paediatric Neurology'),
  (781, 1000122, 'm42', 'Neuromuscular Disorders', 'Paediatric Neurology'),
  (782, 1000114, 'm52', 'Adrenergic Blockers', 'Autonomic Nervous System'),
  (783, 1000114, 'm53', 'Skeletal Muscle Relaxants', 'Autonomic Nervous System'),
  (784, 1000114, 'm54', 'General and Local Anaesthetics', 'Central and Peripheral Nervous System'),
  (785, 1000114, 'm55', 'Sedative-Hypnotics and Alcohol', 'Central and Peripheral Nervous System'),
  (786, 1000114, 'm56', 'Antipsychotic Drugs', 'Central and Peripheral Nervous System'),
  (787, 1000114, 'm57', 'Antiparkinsonian Drugs', 'Central and Peripheral Nervous System'),
  (788, 1000114, 'm58', 'Macrolides and Other Protein Synthesis Inhibitors', 'Antimicrobials'),
  (789, 1000114, 'm59', 'Autacoids - Histamine, Serotonin and Prostaglandins', 'Autacoids'),
  (790, 1000114, 'm60', 'Heavy Metal Poisoning, Chelators and Antidotes', 'Toxicology'),
  (791, 1000127, 'm20', 'Nuclear Medicine', 'Fundamentals of Radiology'),
  (792, 1000127, 'm21', 'Cardiovascular Imaging', 'Cardiovascular Imaging'),
  (793, 1000110, 'm40', 'Blood and Haemostasis', 'Blood'),
  (794, 1000110, 'm41', 'Autonomic Nervous System', 'Central Nervous System'),
  (795, 1000110, 'm42', 'Body Temperature Regulation', 'Central Nervous System'),
  (796, 1000110, 'm43', 'Adrenal Physiology', 'Endocrine Physiology'),
  (797, 1000187, 'm27', 'Cell Biology and Membrane Transport', 'Cell Biology'),
  (798, 1000187, 'm28', 'Hormone Action and Signal Transduction', 'Cell Biology'),
  (799, 1000187, 'm29', 'Biological Oxidation and Electron Transport Chain', 'Bioenergetics'),
  (800, 1000187, 'm30', 'Metabolism of Xenobiotics', 'Enzymes and Porphyrins'),
  (801, 1000187, 'm31', 'Nutrition and Energy Metabolism', 'Clinical Biochemistry & Nutrition'),
  (802, 1000187, 'm32', 'Acid-Base Balance and Buffers', 'Clinical Biochemistry & Nutrition'),
  (803, 1000187, 'm33', 'Clinical Biochemistry and Laboratory Techniques', 'Clinical Biochemistry & Nutrition'),
  (804, 1000190, 'm24', 'Pain Medicine', 'Local and Regional Anaesthesia'),
  (805, 1000190, 'm25', 'Geriatric Anaesthesia', 'Anaesthesia in Specific Conditions'),
  (806, 1000190, 'm26', 'Trauma, Fluids and Transfusion in Anaesthesia', 'Anaesthesia in Specific Conditions'),
  (807, 1000116, 'm36', 'Acute Otitis Media and Otitis Media with Effusion', 'Ear'),
  (808, 1000116, 'm37', 'Temporal Bone Fractures and Ear Trauma', 'Ear'),
  (809, 1000116, 'm38', 'Hearing Aids and Implantable Devices', 'Ear'),
  (810, 1000116, 'm39', 'Oral Cavity Lesions', 'Oral Cavity'),
  (811, 1000116, 'm40', 'Head and Neck Cancer and Neck Dissection', 'Head and Neck'),
  (812, 1000116, 'm41', 'Foreign Bodies in ENT', 'Head and Neck'),
  (813, 1000112, 'm64', 'Laboratory Techniques and Sample Collection', 'General Pathology'),
  (814, 1000112, 'm65', 'Oral Cavity and Salivary Gland Pathology', 'Gastrointestinal System'),
  (815, 1000112, 'm66', 'CNS Tumours', 'Nervous System'),
  (816, 1000161, 'm33', 'Neurobiology of Behaviour', 'Facets of Psychiatry'),
  (817, 1000161, 'm34', 'Psychology - Learning, Memory and Development', 'Facets of Psychiatry'),
  (818, 1000161, 'm35', 'Psychiatric Epidemiology, Classification and Mental Health Law', 'Clinical Psychiatry'),
  (819, 1000161, 'm36', 'Death, Dying and Grief', 'Neurosis'),
  (820, 1000115, 'm21', 'Forensic Science - Blood Stains, Trace Evidence and DNA', 'Identification'),
  (821, 1000115, 'm22', 'Medical Ethics, Negligence and Legal Procedure', 'Medical Jurisprudence'),
  (822, 1000115, 'm23', 'Torture and Custodial Violence', 'Injuries'),
  (823, 1000115, 'm24', 'Forensic Psychiatry', 'Forensic Psychiatry'),
  (824, 1000115, 'm25', 'Drugs of Abuse', 'Toxicology'),
  (825, 1000155, 'm44', 'Puerperium and Lactation', 'Labor and Puerperium'),
  (826, 1000155, 'm45', 'Genital Fistulae and Urinary Incontinence', 'General Gynaecology'),
  (827, 1000155, 'm46', 'Gynaecological Procedures and Endoscopy', 'Gynaecological Procedures'),
  (828, 1000117, 'm26', 'Ocular Pharmacology', 'Ocular Pharmacology'),
  (829, 1000117, 'm27', 'Community Ophthalmology', 'Practical Ophthalmology'),
  (830, 1000141, 'm30', 'Bone and Cartilage Biology', 'Basic Sciences'),
  (831, 1000124, 'm24', 'Dermatological Therapy and Procedures', 'Clinical Dermatology'),
  (832, 1000109, 'm58', 'Larynx', 'Head and Neck');
select setval('public.modules_id_seq', (select max(id) from public.modules));

-- resolve new-topic targets to their new module ids
update review.refile r set to_module = m.id
from public.modules m join public.subjects s on s.id = m.subject_id,
     public.modules f join public.subjects fs on fs.id = f.subject_id
where r.to_module is null and r.new_topic is not null and f.id = r.from_module
  and s.name = coalesce(r.to_subject, fs.name) and m.name = r.new_topic and m.id >= 741;

do $$ begin
  if exists (select 1 from review.refile where to_module is null) then
    raise exception 'refile: % questions have no target topic', (select count(*) from review.refile where to_module is null);
  end if;
end $$;

update public.questions q set module_id = r.to_module
from review.refile r
where q.id = r.question_id and q.module_id = r.from_module and r.to_module <> r.from_module;

update review.refile set approved = true, applied_at = now() where to_module <> from_module;

-- a question moved to another subject carries that subject's name, where it had one
update public.questions q set subject = s.name
from review.refile r join public.modules m on m.id = r.to_module join public.subjects s on s.id = m.subject_id
where q.id = r.question_id and r.to_subject is not null and q.subject is not null;

update public.subjects s set
  module_count = (select count(*) from public.modules m where m.subject_id = s.id);

commit;

-- UNDO (run manually only if needed):
-- begin;
-- update public.questions q set module_id = r.from_module from review.refile r
--   where q.id = r.question_id and r.applied_at is not null;
-- update review.refile set applied_at = null where applied_at is not null;
-- delete from public.modules where id between 741 and 832;
-- commit;
