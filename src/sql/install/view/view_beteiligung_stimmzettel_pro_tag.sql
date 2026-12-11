DELIMITER ;
CREATE OR REPLACE VIEW `view_beteiligung_stimmzettel` AS (
    select
        cast(`wahlschein`.`updated_at` as date) AS `datum_ts`,
        cast(`wahlschein`.`updated_at` as date) AS `datum`,
        `wahlschein`.`wahlscheinstatus` AS `wahlscheinstatus`,
        `wahlschein`.`stimmzettel` AS `stimmzettel`,
        `x`.`waehler` AS `ges_SZ`,
        `x`.`name` AS `SZ`,
        sum(if(`wahlschein`.`abgabetyp` = 1, 1, 0)) AS `briefwahl`,
        sum(if(`wahlschein`.`abgabetyp` = 1, 1, 0)) * 1000 / `x`.`waehler` AS `briefwahl_prozent`,
        sum(if(`wahlschein`.`abgabetyp` = 2, 1, 0)) AS `onlinewahl`,
        sum(if(`wahlschein`.`abgabetyp` = 2, 1, 0)) * 1000 / `x`.`waehler` AS `onlinewahl_prozent`
    from
        (
            `wahlschein`
            join (
                select
                    `stimmzettel`.`name` AS `name`,
                    `stimmzettel`.`id` AS `id`,
                    count(
                        distinct concat(
                            `wahlschein`.`wahlscheinnummer`,
                            `wahlschein`.`wahlscheinstatus`
                        )
                    ) AS `waehler`
                from
                    (
                        `stimmzettel`
                        join `wahlschein` on(`wahlschein`.`stimmzettel` = `stimmzettel`.`id`)
                    )
                group by
                    `stimmzettel`.`id`
            ) `x` on(`wahlschein`.`stimmzettel` = `x`.`id`)
        )
    where
        `wahlschein`.`wahlscheinstatus` = 2
    group by
        cast(`wahlschein`.`updated_at` as date),
        `wahlschein`.`wahlscheinstatus`,
        `wahlschein`.`stimmzettel`
);

CREATE
OR REPLACE VIEW `view_beteiligung_stimmzettel_pro_tag` AS (
    select
        distinct `view_beteiligung_stimmzettel`.`datum` AS `datum`
    from
        `view_beteiligung_stimmzettel`
);

call fill_ds('view_beteiligung_stimmzettel_pro_tag');
call fill_ds('view_beteiligung_stimmzettel');

call fill_ds_column('view_beteiligung_stimmzettel_pro_tag');
call fill_ds_column('view_beteiligung_stimmzettel');
