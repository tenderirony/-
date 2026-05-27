function media = media_process(gdp, unemployment, policy, params, t, last_tone)
%MEDIA_PROCESS Public opinion/media tone responds to macro conditions.

gdp_signal = log(1 + gdp / params.N);
raw_tone = params.media_gdp_weight .* gdp_signal ...
    + params.media_unemployment_weight .* unemployment ...
    + params.media_policy_weight .* policy.confidence_effect ...
    + params.media_shock_sigma .* randn();

if t == params.media_shock_time
    raw_tone = raw_tone + params.media_shock_size;
end

tone = params.media_persistence .* last_tone + (1 - params.media_persistence) .* raw_tone;
tone = tone + params.media_sensationalism .* sign(tone) .* abs(tone).^1.2;

media.tone = clamp(tone, -2, 2);
media.raw_tone = raw_tone;
end
