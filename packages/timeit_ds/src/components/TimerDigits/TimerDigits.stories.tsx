import type { Meta, StoryObj } from '@storybook/react-vite';
import { TimerDigits } from './TimerDigits';

const meta = {
  title: 'Components/TimerDigits',
  component: TimerDigits,
  tags: ['autodocs'],
} satisfies Meta<typeof TimerDigits>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
