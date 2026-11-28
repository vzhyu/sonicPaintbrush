//1/2: Run this chunk to load SynthDefs.
(
s.waitForBoot({
	SynthDef.new(\roar, {
		arg freq, rq, amp, pan, atk, rel, out;
		var sig, env;
		env = EnvGen.ar(Env.new([0, 1, 0], [atk, rel], [10, -10]), doneAction:2);
		sig = 10.collect({
			arg i;
			var partialFreq;
			partialFreq = freq*(i+1);
			BPF.ar(
				in: BrownNoise.ar(),
				freq: partialFreq,
				rq: rq,
				mul: 1/sqrt(rq)*(0.9.pow(i))
			);
		});
		sig = sig.sum;
		sig = sig * env;
		sig = sig * amp;
		sig = Pan2.ar(sig, pan);
		Out.ar(out, sig)
	}).add;

	SynthDef.new(\grain, {
		arg in, out,
		rate, dur,
		randHi, randLo;
		var inSig, sig0, sig1, outSig, sig;
		inSig = In.ar(in, 2);
		sig0 = GrainIn.ar(
			numChannels: 1,
			trigger: Impulse.ar(rate),
			dur: dur,
			in: inSig[0]
		);
		sig1 = GrainIn.ar(
			numChannels: 1,
			trigger: Impulse.ar(rate),
			dur: dur,
			in: inSig[1]
		);
		outSig = [sig0, sig1];
		Out.ar(out, outSig);
	}).add;

	SynthDef.new(\reverb, {
		arg in, out,
		mix, room, damp;
		var inSig, sig;
		inSig = In.ar(in, 2);
		sig = FreeVerb.ar(inSig, mix, room, damp);
		Out.ar(out, sig);
	}).add;
});
)

//2/2: Run this chunk for sound.
(
~grainBus0 = Bus.audio(s, 2);
~grainBus1 = Bus.audio(s, 2);
~reverbBus = Bus.audio(s, 2);

Synth(\grain, [
	\in, ~grainBus0, \out, ~reverbBus,
	\rate, 5, \dur, 0.01,
	\randLo, 0.2, \randHi, 2
], addAction:\addToTail);

Synth(\grain, [
	\in, ~grainBus1, \out, ~reverbBus,
	\rate, 1000, \dur, 0.001,
	\randLo, 0.2, \randHi, 2
], addAction:\addToTail);

Synth(\reverb, [
	\in, ~reverbBus, \out, 0,
	\mix, 1, \room, 1, \damp, 1
], addAction:\addToTail);

Synth(\roar, [
	\freq, 48, \rq, 0.001,
	\amp, 2, \pan, 0,
	\atk, 1, \rel, 30,
	\out, ~grainBus0
]);

Synth(\roar, [
	\freq, 48, \rq, 0.001,
	\amp, 0.3, \pan, 0,
	\atk, 1, \rel, 30,
	\out, ~grainBus1
]);
)

