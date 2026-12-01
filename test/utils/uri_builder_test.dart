// Copyright (c) 2021-present, Kinescope
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'package:flutter_kinescope_sdk/src/data/player_parameters.dart';
import 'package:flutter_kinescope_sdk/src/utils/uri_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UriBuilder', () {
    group('buildEmbeddedVideoUri', () {
      test('builds valid Uri', () {
        final uri = UriBuilder.buildVideoUri(videoId: 'test');

        expect(
          uri.toString(),
          equals('https://kinescope.io/test'),
        );
      });

      test('appends drmAuthToken query', () {
        final uri = UriBuilder.buildVideoUri(
          videoId: 'test',
          drmAuthToken: 'token-123',
        );

        expect(
          uri.toString(),
          equals('https://kinescope.io/test?drmauthtoken=token-123'),
        );
      });
    });

    group('parametersToUI watermark', () {
      test('passes every watermark field', () {
        const params = PlayerParameters(
          watermark: WatermarkParameters(
            text: 'user-42',
            mode: 'stripes',
            scale: 0.5,
            displayTimeout: WatermarkDisplayTimeout(visible: 3000, hidden: 1000),
            color: '#FF000080',
          ),
        );

        expect(
          UriBuilder.parametersToUI(params, escape: false)?['watermark'],
          equals({
            'mode': 'stripes',
            'text': 'user-42',
            'scale': '0.5',
            'displayTimeout': {'visible': '3000', 'hidden': '1000'},
            'color': '#FF000080',
          }),
        );
      });

      test('equal show and hide time is a number', () {
        const params = PlayerParameters(
          watermark: WatermarkParameters(
            text: 'a',
            displayTimeout: WatermarkDisplayTimeout.both(2000),
          ),
        );

        expect(
          (UriBuilder.parametersToUI(params, escape: false)?['watermark']
              as Map?)?['displayTimeout'],
          equals('2000'),
        );
      });

      test('blank text has no watermark', () {
        expect(const WatermarkParameters(text: '   ').hasText, isFalse);
        expect(const WatermarkParameters().hasText, isFalse);
        expect(const WatermarkParameters(text: 'a').hasText, isTrue);
      });
    });

    group('parametersToBehavior', () {
      test('returns null on empty parameters', () {
        const params = PlayerParameters();

        expect(UriBuilder.parametersToBehavior(params), isNull);
      });
      test('returns valid map', () {
        const params = PlayerParameters(
          autoplay: true,
          muted: true,
          loop: true,
        );

        expect(
          UriBuilder.parametersToBehavior(params),
          equals(
            {'autoPlay': 'true', 'muted': 'true', 'loop': 'true'},
          ),
        );
      });
    });
  });
}
