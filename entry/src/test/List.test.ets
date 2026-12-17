import localUnitTest from './LocalUnit.test';
import engineTest from './MistEngine.test';
import persistenceTest from './MistPersistence.test';
import contentTest from './MistContent.test';

export default function testsuite() {
  localUnitTest();
  contentTest();
  engineTest();
  persistenceTest();
}