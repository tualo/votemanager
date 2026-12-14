delimiter ;
CREATE OR REPLACE VIEW `view_blocksystem_status_blocks_wahlscheine` AS (
    select
        `wahlschein`.`id` AS `id`,
        concat(
            `wahlschein`.`blocknumber`,
            `wahlschein`.`wahlscheinstatus`
        ) AS `blocks_id`,
        cast(`wahlschein`.`updated_at` as date) AS `letzte_aenderung`,
        `wahlschein`.`wahlscheinstatus` AS `wahlscheinstatus`,
        `wahlschein`.`wahlscheinnummer` AS `wahlscheinnummer`,
        `wahlberechtigte`.`identnummer` AS `identnummer`,
        `wahlschein`.`blocknumber` AS `blocknumber`,
        `wahlscheinstatus`.`name` AS `name`,
        `stimmzettel`.`name` AS `stimmzettel`
    from
        (
            (
                (
                    `wahlschein`
                    join `wahlscheinstatus` on(
                        `wahlschein`.`wahlscheinstatus` = `wahlscheinstatus`.`id`
                    )
                )
                join `wahlberechtigte` on(
                    `wahlschein`.`wahlberechtigte` = `wahlberechtigte`.`id`
                )
            )
            join `stimmzettel` on(
                `wahlschein`.`stimmzettel` = `stimmzettel`.`id`
            )
        )
    where
        `wahlschein`.`blocknumber` <> '0'
);