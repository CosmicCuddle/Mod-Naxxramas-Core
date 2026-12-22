-- REVIEW ONLY. Existing choice identities recovered from owner item export
-- and master-approved names. Accept any original ordering, never reorder.
-- Expect quantity one per original choice; actual installed quantity must be
-- checked before activation. No permanent changes, no automatic registration.
START TRANSACTION;
UPDATE quest_template
SET RewardChoiceItemID5=102043, RewardChoiceItemQuantity5=1, RewardChoiceItemID6=102044, RewardChoiceItemQuantity6=1
WHERE ID=5730
  AND RewardChoiceItemID1 IN (15424,15443,15444,15445) AND RewardChoiceItemQuantity1=1
  AND RewardChoiceItemID2 IN (15424,15443,15444,15445) AND RewardChoiceItemQuantity2=1
  AND RewardChoiceItemID3 IN (15424,15443,15444,15445) AND RewardChoiceItemQuantity3=1
  AND RewardChoiceItemID4 IN (15424,15443,15444,15445) AND RewardChoiceItemQuantity4=1
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND 15424 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3,RewardChoiceItemID4)
  AND 15443 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3,RewardChoiceItemID4)
  AND 15444 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3,RewardChoiceItemID4)
  AND 15445 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3,RewardChoiceItemID4)
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102043,102044) AND bonding=1 AND Quality=2 AND stackable=1)=2;
SELECT ROW_COUNT() AS quest_5730_fixture_updated;

UPDATE quest_template
SET RewardChoiceItemID3=102045, RewardChoiceItemQuantity3=1, RewardChoiceItemID4=102046, RewardChoiceItemQuantity4=1
WHERE ID=5724
  AND RewardChoiceItemID1 IN (15452,15453) AND RewardChoiceItemQuantity1=1
  AND RewardChoiceItemID2 IN (15452,15453) AND RewardChoiceItemQuantity2=1
  AND RewardChoiceItemID3=0 AND RewardChoiceItemQuantity3=0
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND 15452 IN (RewardChoiceItemID1,RewardChoiceItemID2)
  AND 15453 IN (RewardChoiceItemID1,RewardChoiceItemID2)
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102045,102046) AND bonding=1 AND Quality=2 AND stackable=1)=2;
SELECT ROW_COUNT() AS quest_5724_fixture_updated;

UPDATE quest_template
SET RewardChoiceItemID4=102047, RewardChoiceItemQuantity4=1
WHERE ID=5725
  AND RewardChoiceItemID1 IN (15449,15450,15451) AND RewardChoiceItemQuantity1=1
  AND RewardChoiceItemID2 IN (15449,15450,15451) AND RewardChoiceItemQuantity2=1
  AND RewardChoiceItemID3 IN (15449,15450,15451) AND RewardChoiceItemQuantity3=1
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND 15449 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND 15450 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND 15451 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102047) AND bonding=1 AND Quality=2 AND stackable=1)=1;
SELECT ROW_COUNT() AS quest_5725_fixture_updated;

UPDATE quest_template
SET RewardChoiceItemID4=102047, RewardChoiceItemQuantity4=1
WHERE ID=14356
  AND RewardChoiceItemID1 IN (15449,15450,15451) AND RewardChoiceItemQuantity1=1
  AND RewardChoiceItemID2 IN (15449,15450,15451) AND RewardChoiceItemQuantity2=1
  AND RewardChoiceItemID3 IN (15449,15450,15451) AND RewardChoiceItemQuantity3=1
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND 15449 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND 15450 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND 15451 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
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
