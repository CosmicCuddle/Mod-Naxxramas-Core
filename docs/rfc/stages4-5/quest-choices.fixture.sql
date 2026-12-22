-- REVIEW ONLY. No automatic updater registration. No permanent changes.
-- Preliminary occupancy guard. Before activation, compare original installed
-- choice IDs/quantities and verify the complete quest preimages.
-- Preserve all existing choices, objectives, requirements, phases and NPCs.
START TRANSACTION;
UPDATE quest_template
SET RewardChoiceItemID5=102043, RewardChoiceItemQuantity5=1, RewardChoiceItemID6=102044, RewardChoiceItemQuantity6=1
WHERE ID=5730
  AND RewardChoiceItemID1>0 AND RewardChoiceItemQuantity1>0
  AND RewardChoiceItemID2>0 AND RewardChoiceItemQuantity2>0
  AND RewardChoiceItemID3>0 AND RewardChoiceItemQuantity3>0
  AND RewardChoiceItemID4>0 AND RewardChoiceItemQuantity4>0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102043,102044) AND bonding=1 AND Quality=2 AND stackable=1)=2;
SELECT ROW_COUNT() AS quest_5730_fixture_updated;

UPDATE quest_template
SET RewardChoiceItemID3=102045, RewardChoiceItemQuantity3=1, RewardChoiceItemID4=102046, RewardChoiceItemQuantity4=1
WHERE ID=5724
  AND RewardChoiceItemID1>0 AND RewardChoiceItemQuantity1>0
  AND RewardChoiceItemID2>0 AND RewardChoiceItemQuantity2>0
  AND RewardChoiceItemID3=0 AND RewardChoiceItemQuantity3=0
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102045,102046) AND bonding=1 AND Quality=2 AND stackable=1)=2;
SELECT ROW_COUNT() AS quest_5724_fixture_updated;

UPDATE quest_template
SET RewardChoiceItemID4=102047, RewardChoiceItemQuantity4=1
WHERE ID=5725
  AND RewardChoiceItemID1>0 AND RewardChoiceItemQuantity1>0
  AND RewardChoiceItemID2>0 AND RewardChoiceItemQuantity2>0
  AND RewardChoiceItemID3>0 AND RewardChoiceItemQuantity3>0
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102047) AND bonding=1 AND Quality=2 AND stackable=1)=1;
SELECT ROW_COUNT() AS quest_5725_fixture_updated;

UPDATE quest_template
SET RewardChoiceItemID4=102047, RewardChoiceItemQuantity4=1
WHERE ID=14356
  AND RewardChoiceItemID1>0 AND RewardChoiceItemQuantity1>0
  AND RewardChoiceItemID2>0 AND RewardChoiceItemQuantity2>0
  AND RewardChoiceItemID3>0 AND RewardChoiceItemQuantity3>0
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102047) AND bonding=1 AND Quality=2 AND stackable=1)=1;
SELECT ROW_COUNT() AS quest_14356_fixture_updated;

UPDATE quest_template
SET RewardChoiceItemID1=102048, RewardChoiceItemQuantity1=1, RewardChoiceItemID2=102049, RewardChoiceItemQuantity2=1
WHERE ID=5761
  AND RewardChoiceItemID1=0 AND RewardChoiceItemQuantity1=0
  AND RewardChoiceItemID2=0 AND RewardChoiceItemQuantity2=0
  AND RewardChoiceItemID3=0 AND RewardChoiceItemQuantity3=0
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102048,102049) AND bonding=1 AND Quality=2 AND stackable=1)=2;
SELECT ROW_COUNT() AS quest_5761_fixture_updated;
ROLLBACK;
