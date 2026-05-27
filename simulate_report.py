import json
import numpy as np


def normalize01(x):
    xmin = np.min(x)
    xmax = np.max(x)
    if xmax - xmin <= np.finfo(float).eps:
        return np.zeros_like(x)
    return (x - xmin) / (xmax - xmin)


def clamp(x, lo, hi):
    return np.minimum(np.maximum(x, lo), hi)


def gini(x):
    x = np.maximum(np.asarray(x, dtype=float).reshape(-1), 0)
    if x.size == 0 or x.sum() <= np.finfo(float).eps:
        return 0.0
    x = np.sort(x)
    n = x.size
    return float((2 * np.arange(1, n + 1) @ x) / (n * x.sum()) - (n + 1) / n)


def progressive_tax(income, p):
    avg_income = np.mean(income) + np.finfo(float).eps
    relative_income = income / avg_income
    rate = p["base_tax_rate"] + p["tax_progressivity"] * (relative_income / (1 + relative_income))
    return np.maximum(0, rate * income)


def params():
    return {
        "N": 1200,
        "T": 240,
        "num_classes": 3,
        "capitalist_share": 0.08,
        "pet_bourgeois_share": 0.17,
        "department1_share": 0.45,
        "initial_means_of_production": 24.0,
        "initial_worker_means": 0.15,
        "constant_capital_rate": 0.42,
        "variable_capital_rate": 0.36,
        "surplus_value_rate": 0.85,
        "self_employed_surplus_rate": 0.24,
        "wage_floor": 0.42,
        "reserve_army_pressure": 0.26,
        "accumulation_rate": 0.42,
        "capital_depreciation": 0.018,
        "department1_productivity": 1.08,
        "department2_productivity": 0.95,
        "department_balance_sensitivity": 0.20,
        "worker_bargaining_weight": 0.16,
        "init_wealth_mean": 10.0,
        "init_wealth_sigma": 0.75,
        "base_skill_mean": 0.0,
        "base_skill_sigma": 0.45,
        "cognitive_noise_min": 0.03,
        "cognitive_noise_max": 0.35,
        "effort_min": 0.25,
        "effort_max": 0.95,
        "luck_sigma": 0.16,
        "consumption_propensity": 0.58,
        "precautionary_saving": 0.10,
        "sentiment_persistence": 0.72,
        "sentiment_income_weight": 0.13,
        "sentiment_media_weight": 0.18,
        "sentiment_peer_weight": 0.16,
        "sentiment_policy_weight": 0.08,
        "sentiment_noise": 0.08,
        "aspiration_growth": 0.003,
        "learning_base": 0.010,
        "learning_effort_weight": 0.025,
        "learning_sentiment_weight": 0.012,
        "learning_cost": 0.10,
        "skill_depreciation": 0.001,
        "base_wage": 1.2,
        "productivity_scale": 1.0,
        "demand_to_jobs": 0.42,
        "job_matching_noise": 0.25,
        "unemployment_benefit": 0.35,
        "avg_degree": 10,
        "homophily": 0.72,
        "cross_class_links": 2,
        "media_persistence": 0.78,
        "media_gdp_weight": 0.18,
        "media_unemployment_weight": -0.24,
        "media_policy_weight": 0.10,
        "media_shock_sigma": 0.12,
        "media_sensationalism": 0.35,
        "tax_progressivity": 0.18,
        "base_tax_rate": 0.08,
        "transfer_share": 0.86,
        "stimulus_unemployment_threshold": 0.12,
        "stimulus_intensity": 0.22,
        "education_subsidy": 0.04,
        "policy_shock_time": 80,
        "media_shock_time": 120,
        "media_shock_size": -0.9,
        "technology_shock_time": 160,
        "technology_shock_size": 0.18,
    }


def initialize(p, rng):
    N = p["N"]
    wealth = np.exp(np.log(p["init_wealth_mean"]) + p["init_wealth_sigma"] * rng.standard_normal(N))
    skill = np.exp(p["base_skill_mean"] + p["base_skill_sigma"] * rng.standard_normal(N))
    origin_resource = normalize01(wealth + 2 * skill + rng.standard_normal(N))
    edges = np.quantile(origin_resource, np.linspace(0, 1, p["num_classes"] + 1))
    social_class = np.digitize(origin_resource, edges[1:-1], right=False) + 1

    class_draw = rng.random(N)
    class_position = np.full(N, 3)
    class_position[class_draw <= p["capitalist_share"] + p["pet_bourgeois_share"]] = 2
    class_position[class_draw <= p["capitalist_share"]] = 1

    department = np.full(N, 2)
    department[rng.random(N) <= p["department1_share"]] = 1

    means = p["initial_worker_means"] * rng.random(N)
    cap = class_position == 1
    petty = class_position == 2
    means[cap] = p["initial_means_of_production"] * np.exp(0.45 * rng.standard_normal(cap.sum()))
    means[petty] = 0.18 * p["initial_means_of_production"] * np.exp(0.35 * rng.standard_normal(petty.sum()))

    return {
        "wealth": wealth,
        "skill": skill,
        "origin_resource": origin_resource,
        "social_class": social_class,
        "class_position": class_position,
        "department": department,
        "means": np.maximum(0, means),
        "effort_trait": p["effort_min"] + (p["effort_max"] - p["effort_min"]) * rng.random(N),
        "luck_trait": p["luck_sigma"] * rng.standard_normal(N),
        "sentiment": 0.15 * rng.standard_normal(N),
        "future": 0.10 * rng.standard_normal(N),
        "aspiration": 0.8 + 0.8 * origin_resource + 0.2 * rng.standard_normal(N),
        "employed": rng.random(N) > 0.08,
        "income": np.zeros(N),
        "gross_income": np.zeros(N),
        "consumption": np.zeros(N),
        "learning": np.zeros(N),
        "media_exposure": 0.25 + 0.70 * rng.random(N),
        "policy_trust": 0.15 + 0.70 * rng.random(N),
    }


def create_network(p, a, rng):
    N = p["N"]
    A = np.zeros((N, N))
    for i in range(N):
        same = np.where(a["social_class"] == a["social_class"][i])[0]
        same = same[same != i]
        other = np.where(a["social_class"] != a["social_class"][i])[0]
        same_count = max(1, round(p["avg_degree"] * p["homophily"]))
        other_count = max(1, p["cross_class_links"])
        same_pick = rng.choice(same, size=min(same_count, same.size), replace=False) if same.size else []
        other_pick = rng.choice(other, size=min(other_count, other.size), replace=False) if other.size else []
        nbrs = np.concatenate([np.asarray(same_pick, dtype=int), np.asarray(other_pick, dtype=int)])
        A[i, nbrs] = 0.5 + rng.random(nbrs.size)
    A = np.maximum(A, A.T)
    row_sum = A.sum(axis=1)
    A = A / np.maximum(row_sum[:, None], 1)
    return A


def run():
    p = params()
    rng = np.random.default_rng(7)
    a = initialize(p, rng)
    A = create_network(p, a, rng)
    N = p["N"]
    last_gdp = N * p["base_wage"]
    last_unemployment = np.mean(~a["employed"])
    last_media_tone = 0.0
    history = []
    flow_counts = []
    class_initial_counts = {str(k): int(np.sum(a["class_position"] == k)) for k in [1, 2, 3]}

    for t0 in range(p["T"]):
        t = t0 + 1
        stimulus_switch = last_unemployment > p["stimulus_unemployment_threshold"]
        stimulus = float(stimulus_switch) * p["stimulus_intensity"] * last_gdp
        if t >= p["policy_shock_time"]:
            education_subsidy = p["education_subsidy"] * 1.8
            confidence_effect = 0.12
        else:
            education_subsidy = p["education_subsidy"]
            confidence_effect = 0.03
        transfer = p["transfer_share"] * stimulus / N

        gdp_signal = np.log(1 + last_gdp / N)
        raw_tone = (
            p["media_gdp_weight"] * gdp_signal
            + p["media_unemployment_weight"] * last_unemployment
            + p["media_policy_weight"] * confidence_effect
            + p["media_shock_sigma"] * rng.standard_normal()
        )
        if t == p["media_shock_time"]:
            raw_tone += p["media_shock_size"]
        media_tone = p["media_persistence"] * last_media_tone + (1 - p["media_persistence"]) * raw_tone
        media_tone = media_tone + p["media_sensationalism"] * np.sign(media_tone) * abs(media_tone) ** 1.2
        media_tone = float(clamp(media_tone, -2, 2))

        peer_sentiment = A @ a["sentiment"]
        relative_income_gap = (a["income"] - a["aspiration"]) / (1 + np.abs(a["aspiration"]))
        a["sentiment"] = (
            p["sentiment_persistence"] * a["sentiment"]
            + p["sentiment_income_weight"] * relative_income_gap
            + p["sentiment_media_weight"] * a["media_exposure"] * media_tone
            + p["sentiment_peer_weight"] * peer_sentiment
            + p["sentiment_policy_weight"] * a["policy_trust"] * confidence_effect
            + p["sentiment_noise"] * rng.standard_normal(N)
        )
        a["sentiment"] = clamp(a["sentiment"], -2, 2)

        a["future"] = clamp(
            0.62 * a["future"] + 0.24 * a["sentiment"] + 0.14 * media_tone - 0.35 * last_unemployment + 0.08 * rng.standard_normal(N),
            -2, 2
        )
        effort = clamp(a["effort_trait"] + 0.16 * a["sentiment"] + 0.10 * a["future"] + 0.06 * rng.standard_normal(N), 0.05, 1.10)
        a["learning"] = np.maximum(0, p["learning_base"] + p["learning_effort_weight"] * effort + p["learning_sentiment_weight"] * np.maximum(a["sentiment"], -0.5) + education_subsidy - p["learning_cost"] / (1 + a["wealth"]))
        a["skill"] = np.maximum(0.05, a["skill"] * (1 - p["skill_depreciation"]) + a["learning"])

        technology = p["productivity_scale"] * (1 + p["technology_shock_size"] if t >= p["technology_shock_time"] else 1)
        dept_prod = np.ones(N)
        dept_prod[a["department"] == 1] = p["department1_productivity"]
        dept_prod[a["department"] == 2] = p["department2_productivity"]
        reserve_gap = last_unemployment - p["stimulus_unemployment_threshold"]
        dept_balance = 1 - p["department_balance_sensitivity"] * abs(reserve_gap)
        potential = np.maximum(0.05, technology * dept_prod * a["skill"] * effort * max(0.55, dept_balance) * (1 + a["luck_trait"] + p["luck_sigma"] * rng.standard_normal(N)))

        owners = np.where((a["class_position"] <= 2) & (a["means"] > 0.05))[0]
        workers = np.where(a["class_position"] == 3)[0]
        cap_power = a["means"][owners] * (1 + 0.10 * a["skill"][owners])
        desired = np.maximum(0, np.rint(p["demand_to_jobs"] * cap_power / max(np.mean(cap_power), np.finfo(float).eps))).astype(int)
        desired[a["class_position"][owners] == 2] = np.minimum(desired[a["class_position"][owners] == 2], 2)
        total_jobs = min(workers.size, int(desired.sum()))
        score = potential[workers] + p["job_matching_noise"] * rng.standard_normal(workers.size) + 0.05 * a["origin_resource"][workers]
        employed_workers = workers[np.argsort(score)[::-1][:total_jobs]]
        employed = np.zeros(N, dtype=bool)
        employed[employed_workers] = True

        gross = np.zeros(N)
        c = np.zeros(N)
        v = np.zeros(N)
        m = np.zeros(N)
        flow_from = []
        flow_to = []
        flow_amount = []
        unemployment = 1 - total_jobs / max(workers.size, 1)
        avg_worker_sent = np.mean(a["sentiment"][workers]) if workers.size else 0
        wage_pressure = 1 - p["reserve_army_pressure"] * unemployment + p["worker_bargaining_weight"] * avg_worker_sent
        wage_rate = max(p["wage_floor"], p["base_wage"] * wage_pressure)
        remaining = list(employed_workers)
        for owner, d in zip(owners, desired):
            hired_count = min(int(d), len(remaining))
            if hired_count <= 0:
                continue
            hired = np.array(remaining[:hired_count], dtype=int)
            remaining = remaining[hired_count:]
            labor_value = np.sum(wage_rate * potential[hired])
            c[owner] = p["constant_capital_rate"] * a["means"][owner]
            v[owner] = p["variable_capital_rate"] * labor_value
            m_owner = p["surplus_value_rate"] * v[owner] * (1 + 0.10 * a["skill"][owner])
            if a["class_position"][owner] == 2:
                own_labor = wage_rate * potential[owner]
                m_owner += p["self_employed_surplus_rate"] * own_labor
                gross[owner] += own_labor
            m[owner] = max(0, m_owner)
            gross[owner] += m[owner]
            gross[hired] = np.maximum(p["wage_floor"], wage_rate * potential[hired])
            flow_from.extend([int(owner)] * hired.size)
            flow_to.extend([int(x) for x in hired])
            flow_amount.extend([float(x) for x in gross[hired]])
            flow_from.extend([int(x) for x in hired])
            flow_to.extend([int(owner)] * hired.size)
            flow_amount.extend([float(m[owner] / max(hired.size, 1))] * hired.size)
        gross[workers[~employed[workers]]] = p["unemployment_benefit"]
        petty_without = (a["class_position"] == 2) & (gross == 0)
        self_labor = wage_rate * potential[petty_without]
        self_surplus = p["self_employed_surplus_rate"] * self_labor
        c[petty_without] = p["constant_capital_rate"] * a["means"][petty_without]
        v[petty_without] = p["variable_capital_rate"] * self_labor
        m[petty_without] = self_surplus
        gross[petty_without] = self_labor + self_surplus

        tax = progressive_tax(gross, p)
        income = np.maximum(0, gross - tax + transfer)
        desired_cons = p["consumption_propensity"] * income * (1 + 0.10 * a["sentiment"]) - p["precautionary_saving"] * np.maximum(0, -a["future"]) * income
        consumption = clamp(desired_cons, 0.02, a["wealth"] + income)
        a["wealth"] = np.maximum(0, a["wealth"] + income - consumption)
        investment = p["accumulation_rate"] * np.maximum(0, m)
        a["means"] = np.maximum(0, a["means"] * (1 - p["capital_depreciation"]) + investment)
        a["aspiration"] = a["aspiration"] * (1 + p["aspiration_growth"]) + 0.05 * income
        a["income"] = income
        a["gross_income"] = gross
        a["consumption"] = consumption
        a["employed"] = employed

        gdp = float(np.sum(c + v + m))
        rec = {
            "gdp": gdp,
            "unemployment": float(unemployment),
            "avg_income": float(np.mean(income)),
            "avg_wealth": float(np.mean(a["wealth"])),
            "consumption": float(np.sum(consumption)),
            "avg_sentiment": float(np.mean(a["sentiment"])),
            "avg_expectation": float(np.mean(a["future"])),
            "avg_skill": float(np.mean(a["skill"])),
            "gini_wealth": gini(a["wealth"]),
            "gini_income": gini(income),
            "total_constant_capital": float(np.sum(c)),
            "total_variable_capital": float(np.sum(v)),
            "total_surplus_value": float(np.sum(m)),
            "avg_exploitation_rate": float(np.sum(m) / max(np.sum(v), np.finfo(float).eps)),
            "total_means_of_production": float(np.sum(a["means"])),
            "capitalist_wealth_share": float(np.sum(a["wealth"][a["class_position"] == 1]) / max(np.sum(a["wealth"]), np.finfo(float).eps)),
            "department1_output": float(np.sum((c + v + m)[a["department"] == 1])),
            "department2_output": float(np.sum((c + v + m)[a["department"] == 2])),
            "department_imbalance": 0.0,
            "media_tone": media_tone,
            "policy_stimulus": float(stimulus),
            "education_subsidy": float(education_subsidy),
        }
        flow_counts.append(len(flow_amount))
        rec["department_imbalance"] = float((rec["department1_output"] - rec["department2_output"]) / max(rec["department1_output"] + rec["department2_output"], np.finfo(float).eps))
        history.append(rec)
        last_gdp = gdp
        last_unemployment = unemployment
        last_media_tone = media_tone

    first = history[0]
    final = history[-1]
    out = {
        "method": "Python reimplementation of current MATLAB equations because MATLAB batch crashes in this environment",
        "seed": 7,
        "N": p["N"],
        "T": p["T"],
        "class_initial_counts": class_initial_counts,
        "initial_recorded": first,
        "final": final,
        "changes": {k: final[k] - first[k] for k in ["gdp", "unemployment", "avg_income", "avg_wealth", "gini_wealth", "gini_income", "total_surplus_value", "avg_exploitation_rate", "total_means_of_production", "capitalist_wealth_share", "department_imbalance", "avg_sentiment", "media_tone"]},
        "flow_summary": {
            "periods": len(flow_counts),
            "min_edges_per_period": int(np.min(flow_counts)),
            "max_edges_per_period": int(np.max(flow_counts)),
            "final_edges": int(flow_counts[-1]),
        },
    }
    print(json.dumps(out, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    run()
