import type { Meta, StoryObj } from '@storybook/react-vite';
import { PhaseChip } from './PhaseChip';

const meta = {
  title: 'Components/PhaseChip',
  component: PhaseChip,
  tags: ['autodocs'],
} satisfies Meta<typeof PhaseChip>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
