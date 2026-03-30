WITH agg AS (
    SELECT
        f.game_site,
        f.game_site_channel,
        c.channel_type,
        f.currency,
        f.game_type,
        b.game_supplier,
        m.game_engine_type,
        u.game_code,
        b.game_classification,
        NVL(a.game_name, 'N/A') AS administered_game_room,
        INITCAP(f.platform) AS platform,
        SUM(f.stake_amount) AS stake_amount,
        SUM(f.bonus_stake_prize_contrib) AS bonus_stake_prize_contrib,
        SUM(f.bonus_stake_no_prize_contrib) AS bonus_stake_no_prize_contrib,
        SUM(f.ticket_wallet_prize_contrib) AS ticket_wallet_prize_contrib,
        SUM(f.ticket_wallet_no_prize_contrib) AS ticket_wallet_no_prize_contrib,
        SUM(NVL(f.stake_amount_free_bet_contrib, 0)) AS stake_amount_free_bet_contrib,
        SUM(NVL(f.pending_stake_amount, 0)) AS pending_stake_amount,
        SUM(f.game_win_po_amount) AS game_win_po_amount,
        SUM(f.amount_returned_cash) AS amount_returned_cash,
        SUM(NVL(f.bonus_po_amount, 0)) AS bonus_po_amount,
        SUM(NVL(f.pending_po_amount, 0)) AS pending_po_amount,
        SUM(f.network_prog_jp_contrib) AS network_prog_jp_contrib,
        SUM(f.private_prog_jp_contrib) AS private_prog_jp_contrib,
        SUM(f.network_feat_jp_contrib) AS network_feat_jp_contrib,
        SUM(f.private_feat_jp_contrib) AS private_feat_jp_contrib,
        SUM(f.base_network_prog_jp_contrib) AS base_network_prog_jp_contrib,
        SUM(f.base_private_prog_jp_contrib) AS base_private_prog_jp_contrib,
        SUM(f.base_network_feat_jp_contrib) AS base_network_feat_jp_contrib,
        SUM(f.base_private_feat_jp_contrib) AS base_private_feat_jp_contrib,
        SUM(f.actual_gaming_win) AS actual_gaming_win,
        SUM(f.free_spin_stake_amount) AS free_spin_stake_amount,
        SUM(f.ticket_wallet_stake_amount) AS ticket_wallet_stake_amount,
        SUM(f.network_adjustment) AS network_adjustment,
        SUM(f.network_prog_jp_cash_po) AS network_prog_jp_cash_po,
        SUM(f.private_prog_jp_cash_po) AS private_prog_jp_cash_po,
        SUM(f.network_feat_jp_cash_po) AS network_feat_jp_cash_po,
        SUM(f.network_feat_jp_bonus_po) AS network_feat_jp_bonus_po,
        SUM(f.private_feat_jp_cash_po) AS private_feat_jp_cash_po,
        SUM(f.private_feat_jp_bonus_po) AS private_feat_jp_bonus_po,
        SUM(f.fixed_amount_jp_cash_po) AS fixed_amount_jp_cash_po,
        SUM(f.fixed_amount_jp_bonus_po) AS fixed_amount_jp_bonus_po
    FROM VW_GAME_PLAY_FINANCIAL_SUM_DLY_REVCALC f
    INNER JOIN gl_game_site_channel c
        ON c.channel = f.game_site_channel
    INNER JOIN vf_game_type_mapping m
        ON f.game_type = m.game_type
    INNER JOIN vf_game_brand b
        ON m.game_brand = b.game_brand
    LEFT JOIN vf_administered_game a
        ON f.config_id = a.config_id
    LEFT JOIN vf_ums_game_type_mapping u
        ON f.game_type = u.game_type
    GROUP BY
        f.game_site,
        f.game_site_channel,
        c.channel_type,
        f.currency,
        f.game_type,
        b.game_supplier,
        m.game_engine_type,
        u.game_code,
        b.game_classification,
        NVL(a.game_name, 'N/A'),
        INITCAP(f.platform)
)
SELECT
    agg.game_site || ',' ||
    agg.game_site_channel || ',' ||
    DECODE(agg.channel_type, 'BINGO', 'Bingo Channel', 'VFOP_POP', 'VFOP Channel') || ',' ||
    agg.currency || ',' ||
    agg.game_type || ',' ||
    CASE
        WHEN SUBSTR(agg.game_type, LENGTH(agg.game_type) - 1, 2) = 'SA' THEN 'Standalone'
        ELSE 'Embedded In Bingo'
    END || ',' ||
    agg.game_supplier || ',' ||
    CASE
        WHEN agg.game_supplier = 'Virtue Fusion' THEN 'Virtue Fusion'
        WHEN agg.game_engine_type = 'GTSGame' THEN 'VF Open Platform'
        WHEN agg.game_engine_type IN ('EdgeGameWallet', 'TestEdgeGameWallet') THEN 'GTS EdGe'
        WHEN agg.game_engine_type = 'GalaxyGameWallet' THEN 'Playtech Casino'
        ELSE SUBSTR(agg.game_engine_type, 1, INSTR(agg.game_engine_type, 'GameWallet') - 1)
    END || ',' ||
    agg.game_code || ',' ||
    CASE
        WHEN agg.game_classification LIKE '%Bingo%' THEN 'Bingo'
        WHEN agg.game_classification LIKE '%Multi Player%' THEN 'Multi Player'
        WHEN agg.game_classification LIKE '%Scratch Card%' THEN 'Scratch Card'
        WHEN agg.game_classification LIKE '%Slot%' OR agg.game_classification LIKE '%Reel%' THEN 'Slots'
        ELSE 'Other Side Game'
    END || ',' ||
    agg.game_classification || ',' ||
    CASE
        WHEN agg.channel_type = 'VFOP_POP'
             AND SUBSTR(agg.game_type, LENGTH(agg.game_type) - 1, 2) = 'SA'
             AND agg.game_supplier NOT IN ('Virtue Fusion', 'Eyecon') THEN 'Playtech Open Platform Business Unit'
        ELSE 'Bingo Business Unit'
    END || ',' ||
    'VF BOS' || ',' ||
    agg.administered_game_room || ',' ||
    agg.platform || ',' ||
    agg.stake_amount || ',' ||
    agg.bonus_stake_prize_contrib || ',' ||
    agg.bonus_stake_no_prize_contrib || ',' ||
    agg.ticket_wallet_prize_contrib || ',' ||
    agg.ticket_wallet_no_prize_contrib || ',' ||
    agg.stake_amount_free_bet_contrib || ',' ||
    agg.pending_stake_amount || ',' ||
    agg.game_win_po_amount || ',' ||
    agg.amount_returned_cash || ',' ||
    agg.bonus_po_amount || ',' ||
    agg.pending_po_amount || ',' ||
    agg.network_prog_jp_contrib || ',' ||
    agg.private_prog_jp_contrib || ',' ||
    agg.network_feat_jp_contrib || ',' ||
    agg.private_feat_jp_contrib || ',' ||
    agg.base_network_prog_jp_contrib || ',' ||
    agg.base_private_prog_jp_contrib || ',' ||
    agg.base_network_feat_jp_contrib || ',' ||
    agg.base_private_feat_jp_contrib || ',' ||
    CASE
        WHEN agg.stake_amount <> 0
            THEN ((agg.stake_amount - agg.game_win_po_amount) * 100) / agg.stake_amount
        ELSE 0
    END || ',' ||
    CASE
        WHEN (
            agg.stake_amount
            - agg.bonus_stake_no_prize_contrib
            - agg.ticket_wallet_no_prize_contrib
            - agg.free_spin_stake_amount
        ) <> 0
            THEN (agg.actual_gaming_win * 100) / (
                agg.stake_amount
                - agg.bonus_stake_no_prize_contrib
                - agg.ticket_wallet_no_prize_contrib
                - agg.free_spin_stake_amount
            )
        ELSE 0
    END || ',' ||
    CASE
        WHEN (
            agg.stake_amount
            - agg.stake_amount_free_bet_contrib
            - agg.bonus_stake_no_prize_contrib
            - agg.bonus_stake_prize_contrib
            - agg.ticket_wallet_stake_amount
            - agg.free_spin_stake_amount
        ) <> 0
            THEN (
                (
                    agg.stake_amount
                    - agg.stake_amount_free_bet_contrib
                    - agg.bonus_stake_no_prize_contrib
                    - agg.bonus_stake_prize_contrib
                    - agg.ticket_wallet_stake_amount
                    - agg.free_spin_stake_amount
                )
                - (
                    agg.game_win_po_amount
                    + agg.amount_returned_cash
                    + agg.bonus_po_amount
                    + agg.pending_po_amount
                )
            ) * 100 / (
                agg.stake_amount
                - agg.stake_amount_free_bet_contrib
                - agg.bonus_stake_no_prize_contrib
                - agg.bonus_stake_prize_contrib
                - agg.ticket_wallet_stake_amount
                - agg.free_spin_stake_amount
            )
        ELSE 0
    END || ',' ||
    agg.network_adjustment || ',' ||
    agg.network_prog_jp_cash_po || ',' ||
    agg.private_prog_jp_cash_po || ',' ||
    agg.network_feat_jp_cash_po || ',' ||
    agg.network_feat_jp_bonus_po || ',' ||
    agg.private_feat_jp_cash_po || ',' ||
    agg.private_feat_jp_bonus_po || ',' ||
    agg.fixed_amount_jp_cash_po || ',' ||
    agg.fixed_amount_jp_bonus_po || ',' ||
    TO_CHAR(SYSTIMESTAMP, 'DD-MON-YY HH24:MI:SS.FF')
FROM agg
ORDER BY 1;
