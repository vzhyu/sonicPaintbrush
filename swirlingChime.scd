//1/2: Run this chunk to load SynthDefs.
(
s.waitForBoot({
	SynthDef(\swirlingChime, {
		arg freq, amp, pan, atk, rel, cutoff, out;
		var sig, env;
		env = EnvGen.ar(Env.new([0, 1, 0], [atk, rel], [3, -5]), doneAction:2);
		sig = 16.collect({
			arg i;
			var partial, partialFreq, mul;
			mul = ((i-7)**(2))*(-0.05);
			mul = mul + 4;
			mul = mul.clip(0, 4);
			mul = mul*((i%3).linexp(0, 2, 1, 0.01));
			mul = mul*LFNoise2.ar(LFNoise2.ar(2).range(0, 1)).range(0, 1);
			partialFreq = freq*(i+1);
			if(i > 0, {
				partialFreq = partialFreq*LFNoise2.ar(LFNoise2.ar(2).range(0, 1)).range(0.9, 1.1);
			});
			partial = SinOsc.ar(freq: partialFreq, phase: rrand(-2pi, 2pi), mul: mul);
		});
		sig = sig.sum;
		sig = sig * env;
		sig = Pan2.ar(sig, pan);
		sig = LPF.ar(sig, cutoff);
		sig = sig * amp;
		Out.ar(out, sig);
	}).add;

	SynthDef.new(\reverb, {
		arg in, out,
		mix, room, damp;
		var inSig, sig;
		inSig = In.ar(in, 2);
		sig = FreeVerb.ar(inSig, mix, room, damp);
		Out.ar(out, sig);
	}).add;
})
)

//2/2: Run this chunk for sound.
(
~reverbBus = Bus.audio(s, 2);
~reverb = Synth(\reverb, [\in, ~reverbBus, \mix, 0.6, \room, 0.5, \damp, 1], addAction:\addToTail);

(
Pbind(
	\instrument, \swirlingChime,
	\scale, Scale.minorPentatonic,
	\degree, Prand((0..5), inf),
	\dur, Pwhite(0.2, 0.5),
	\atk, 0.01,
	\rel, Pfunc({
		arg event;
		var degree, rel;
		degree = event[\degree];
		rel = 5*(0.9.pow(degree));
		rel;
	}),
	\pan, Pseries(1, -0.01),
	\dist, Pfunc({
		arg event;
		abs(event[\pan]);
	}),
	\amp, Pfunc({
		arg event;
		var dist, amp;
		dist = event[\dist];
		amp = dist.linexp(0, 3, 0.1, 0.0001);
		amp;
	}),
	\cutoff, Pfunc({
		arg event;
		var dist, freq, cutoff;
		dist = event[\dist];
		freq = event[\freq];
		cutoff = freq*2*((0.7.pow(dist.linlin(0, 1, 1, 4))));
		cutoff;
	}),
	\out, ~reverbBus
).play;
);
)
