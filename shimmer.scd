//1/2: Run this chunk to load SynthDefs.
(
s.waitForBoot({
	SynthDef.new(\shimmer, {
		arg freq, atk, rel, pan, amp, out;
		var sig, env;
		env = EnvGen.ar(Env.new([0, 1, 0], [atk, rel], [10, -10]), doneAction:2);
		sig = 10.collect({
			arg i;
			var part;
			part = SinOsc.ar(
				freq:freq*(i+1), phase:rrand(-2pi, 2pi), mul:0.02*(0.1.pow(i))
			) +
			SinOsc.ar(
				freq:freq/(i+1), phase:rrand(-2pi, 2pi), mul:0.02*(1.1.pow(i))
			);
		});
		sig = sig.sum;
		sig = sig * env;
		sig = sig * amp;
		sig = Pan2.ar(sig, pan);
		Out.ar(out, sig);
	}).add;

	SynthDef.new(\delay, {
		arg in, out,
		delayTimeLeft, delayTimeRight,
		amp;
		var inSig, sigLeft, sigRight, outSig;
		inSig = In.ar(in, 2);
		sigLeft = inSig[0];
		sigRight = inSig[1];
		sigLeft = CombL.ar(sigLeft, 5, delayTimeLeft, 3);
		sigRight = CombL.ar(sigRight, 5, delayTimeRight, 3);
		outSig = [sigLeft, sigRight];
		outSig = outSig*amp;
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
})
)

//2/2: Run this chunk for sound.
(
~delayBus = Bus.audio(s, 2);
~reverbBus = Bus.audio(s, 2);
Synth(\delay, [\in, ~delayBus, \delayTimeLeft, 0.25, \delayTimeRight, 0.5, \amp, 1, \out, ~reverbBus], addAction:\addToTail);
Synth(\reverb, [\in, ~reverbBus, \mix, 0.33, \room, 0.5, \damp, 0.5, \out, 0], addAction:\addToTail);

(
(1485..1500).do({
	arg freq;
	Synth(\shimmer, [
		\freq, freq,
		\amp, 0.8,
		\atk, 1,
		\rel, 50,
		\pan, rrand(-1.0, 1.0),
		\out, ~delayBus]);
});
)
)


